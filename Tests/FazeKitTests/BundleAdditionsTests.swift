//
//  BundleAdditionsTests.swift
//  FazeKit
//

import UIKit
import XCTest
import FazeKit

class BundleAdditionsTests: XCTestCase {
    private func bundle(info: [String: Any]?) throws -> Bundle {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".bundle")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        self.addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
        if let info = info {
            let data = try PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0)
            try data.write(to: directory.appendingPathComponent("Info.plist"))
        }
        return try XCTUnwrap(Bundle(path: directory.path))
    }

    func testVersionAndBuild() throws {
        let bundle = try self.bundle(info: ["CFBundleShortVersionString": "1.4.2", "CFBundleVersion": "312"])
        XCTAssertEqual(bundle.shortVersionString, "1.4.2")
        XCTAssertEqual(bundle.buildVersionString, "312")
        XCTAssertEqual(bundle.buildNumber, 312)
        XCTAssertTrue(bundle.getVersionAndBuild() == ("1.4.2", 312))
    }

    func testMissingAndNonNumericValues() throws {
        let empty = try self.bundle(info: nil)
        XCTAssertEqual(empty.shortVersionString, "")
        XCTAssertEqual(empty.buildNumber, 0)
        let dotted = try self.bundle(info: ["CFBundleVersion": "1.2.3"])
        XCTAssertEqual(dotted.buildVersionString, "1.2.3")
        XCTAssertEqual(dotted.buildNumber, 0)
    }
}

class NSErrorAdditionsTests: XCTestCase {
    func testAllUnderlyingErrors() {
        let root = NSError(domain: "root", code: 3)
        let middle = NSError(domain: "middle", code: 2, userInfo: [NSUnderlyingErrorKey: root])
        let top = NSError(domain: "top", code: 1, userInfo: [NSUnderlyingErrorKey: middle])
        XCTAssertEqual(top.allUnderlyingErrors.map { $0.domain }, ["middle", "root"])
        XCTAssertTrue(root.allUnderlyingErrors.isEmpty)
        if #available(iOS 14.5, *) {
            let other = NSError(domain: "other", code: 4)
            let multiple = NSError(domain: "top", code: 1, userInfo: [NSUnderlyingErrorKey: middle, NSMultipleUnderlyingErrorsKey: [other]])
            XCTAssertEqual(multiple.allUnderlyingErrors.map { $0.domain }, ["middle", "root", "other"])
        }
    }
}
