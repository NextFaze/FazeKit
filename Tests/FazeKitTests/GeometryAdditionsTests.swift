//
//  GeometryAdditionsTests.swift
//  FazeKit
//

import UIKit
import XCTest
import FazeKit

class GeometryAdditionsTests: XCTestCase {
    func testEdgeInsets() {
        XCTAssertEqual(UIEdgeInsets(equal: 8), UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8))
        XCTAssertEqual(UIEdgeInsets(horizontal: 16, vertical: 4), UIEdgeInsets(top: 4, left: 16, bottom: 4, right: 16))
        XCTAssertEqual(NSDirectionalEdgeInsets(equal: 8), NSDirectionalEdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8))
        XCTAssertEqual(NSDirectionalEdgeInsets(horizontal: 16, vertical: 4), NSDirectionalEdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
    }
}
