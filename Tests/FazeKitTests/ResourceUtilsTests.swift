//
//  ResourceUtilsTests.swift
//  FazeKit
//

import XCTest
import FazeKit

class ResourceUtilsTests: XCTestCase {
    func testDetermineFileType() {
        XCTAssertEqual(ResourceUtils.determineFileType(filename: "a.png"), .png)
        XCTAssertEqual(ResourceUtils.determineFileType(filename: "a.JPG"), .jpg)
        XCTAssertEqual(ResourceUtils.determineFileType(filename: "dir/a.mp4"), .video)
        XCTAssertEqual(ResourceUtils.determineFileType(filename: "a.MOV"), .video)
        XCTAssertEqual(ResourceUtils.determineFileType(filename: "a.pdf"), .pdf)
        XCTAssertEqual(ResourceUtils.determineFileType(filename: "a.plist"), .plist)
        XCTAssertEqual(ResourceUtils.determineFileType(filename: "a.json"), .json)
        XCTAssertEqual(ResourceUtils.determineFileType(filename: "a.txt"), .text)
        XCTAssertEqual(ResourceUtils.determineFileType(filename: "a.jpeg"), .unknown)
        XCTAssertEqual(ResourceUtils.determineFileType(filename: "noextension"), .unknown)
    }

    func testFileHelpersWithABundle() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        try "one\ntwo\nthree".write(to: directory.appendingPathComponent("lines.txt"), atomically: true, encoding: .utf8)
        let bundle = try XCTUnwrap(Bundle(path: directory.path))

        XCTAssertEqual(ResourceUtils.arrayFromFile("lines.txt", bundle: bundle), ["one", "two", "three"])
        XCTAssertNil(ResourceUtils.arrayFromFile("missing.txt", bundle: bundle))
        XCTAssertTrue(ResourceUtils.fileExistsInMainBundle("lines", ofType: "txt", bundle: bundle))
        XCTAssertFalse(ResourceUtils.fileExistsInMainBundle("missing", ofType: "txt", bundle: bundle))
    }
}
