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

    func testHexStringRGB() {
        XCTAssertEqual(UIColor(hexString: "#336699").hexStringRGB, "336699")
        XCTAssertEqual(UIColor(hexString: "369").hexStringRGB, "336699")
        XCTAssertEqual(UIColor(hexString: "ee4136").alphaInt, 255)
    }

    func testHexStringARGBRoundTrip() {
        let color = UIColor(hexString: "#80336699")
        XCTAssertEqual(color.hexStringARGB, "80336699")
        XCTAssertEqual(color.alphaInt, 128)
        XCTAssertEqual(UIColor(hexString: color.htmlStringARGB).hexStringARGB, "80336699")
        XCTAssertEqual(UIColor(hexString: "8369").hexStringARGB, "88336699")
    }

    func testHexStringAlphaParameterMultipliesHexAlpha() {
        XCTAssertEqual(UIColor(hexString: "336699", alpha: 0.5).alphaInt, 128)
        XCTAssertEqual(UIColor(hexString: "80336699", alpha: 0.5).alphaInt, 64)
    }

    func testIntComponentsRound() {
        let color = UIColor(red: 0.999, green: 0.5, blue: 0.001, alpha: 1)
        XCTAssertEqual(color.redInt, 255)
        XCTAssertEqual(color.greenInt, 128)
        XCTAssertEqual(color.blueInt, 0)
        XCTAssertEqual(color.alphaInt, 255)
    }

    func testIntComponentsClampExtendedRange() {
        let color = UIColor(red: 1.2, green: -0.2, blue: 0.5, alpha: 1)
        XCTAssertEqual(color.redInt, 255)
        XCTAssertEqual(color.greenInt, 0)
    }
}
