//
//  DataAdditionsTests.swift
//  FazeKit
//

import XCTest
import FazeKit

class DataAdditionsTests: XCTestCase {
    func testMD5() {
        XCTAssertEqual(Data().md5(), "d41d8cd98f00b204e9800998ecf8427e")
        XCTAssertEqual(Data("The quick brown fox jumps over the lazy dog".utf8).md5(), "9e107d9d372bb6826bd81d3542a419d6")
        XCTAssertEqual("FazeKit".md5(), "8f28a4ed7eea96563f131fd5dbaf0450")
    }

    func testHex() {
        XCTAssertEqual(Data([0x00, 0x0f, 0xa0, 0xff]).hex(), "000fa0ff")
        XCTAssertEqual(Data().hex(), "")
        XCTAssertEqual("AB".hex(), "4142")
    }

    func testBase64URLRoundTrip() {
        let data = Data([0xfb, 0xff, 0xfe, 0x00, 0x01])
        let encoded = data.base64URLEncodedString()
        XCTAssertEqual(encoded, "-__-AAE")
        XCTAssertEqual(Data(base64URLEncoded: encoded), data)
    }

    func testBase64URLEncodingUsesOptions() {
        let data = Data(repeating: 0xff, count: 60)
        XCTAssertFalse(data.base64URLEncodedString().contains("\r\n"))
        XCTAssertTrue(data.base64URLEncodedString(options: .lineLength64Characters).contains("\r\n"))
    }
}
