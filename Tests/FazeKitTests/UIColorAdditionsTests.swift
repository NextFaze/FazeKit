//
//  UIColorAdditionsTests.swift
//  FazeKit
//

import UIKit
import XCTest
import FazeKit

class UIColorAdditionsTests: XCTestCase {
    // Fixed expected values catch a hash that changes between processes.
    func testSourceColorIsStableAcrossLaunches() {
        let color = UIColor(source: "FazeKit")
        var hue: CGFloat = 0, saturation: CGFloat = 0, brightness: CGFloat = 0, alpha: CGFloat = 0
        XCTAssertTrue(color.getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha))
        XCTAssertEqual(hue, 0.91, accuracy: 0.001)
        XCTAssertEqual(brightness, 0.8096, accuracy: 0.001)
    }

    func testSameSourceGivesSameColor() {
        XCTAssertEqual(UIColor(source: "abc").hexStringRGB, UIColor(source: "abc").hexStringRGB)
    }

    func testEmptySourceIsBlack() {
        XCTAssertEqual(UIColor(source: "").hexStringRGB, "000000")
    }
}
