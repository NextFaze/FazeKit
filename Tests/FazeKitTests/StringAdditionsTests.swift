//
// Copyright 2017 NextFaze
//
// Licensed under the Apache License, Version 2.0 (the "License"); you may not
// use this file except in compliance with the License. You may obtain a copy
// of the License at
//
// http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
// WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
// License for the specific language governing permissions and limitations
// under the License.
//
//  StringAdditionsTests.swift
//  FazeKit_Tests
//
//  Created by Ricardo Santos on 19/12/17.
//

import Foundation
import XCTest
import FazeKit

class StringAdditionsTests: XCTestCase {
    
    func testSubscript() {
        let string = "OMG. I can't believe it's a thing!"
        XCTAssertTrue(string[0] == "O", "String.subscript: should return the Character O")
        XCTAssertTrue(string[1] == "M", "String.subscript: should return the Character M")
        XCTAssertTrue(string[2] == "G", "String.subscript: should return the Character G")
    }
    
    func testSubstring() {
        let string = "OMG. Is this even a thing?"
        XCTAssertTrue(string.substring(0, length: 3) == "OMG", "String.substring: should create a new substring")
    }
    
    func testTrim() {
        let string = "   Hello World   \n\n\n "
        XCTAssertTrue(string.trim() == "Hello World", "String.trim(): should remove all whitespace and newlines")
    }
    
    func testRegex() {
        let string = "hello world"
        XCTAssertTrue(string.isMatch("^hello", options: []), "regex didn't match when it should have")
        XCTAssertFalse(string.isMatch("^world", options: []), "regex matched when it shouldn't have")
        
        let ipRegex = "\\b(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\\b"
        XCTAssertEqual("123.45.67.89".getMatches(ipRegex, options: []), ["123", "45", "67", "89"], "Got the wrong matches")
        XCTAssertEqual("500.45.67.89".getMatches(ipRegex, options: []), ["45", "67", "89"], "Got the wrong matches")
    }

    // NSRegularExpression counts UTF-16 units, and an emoji is two of them.
    func testRegexWithEmoji() {
        let string = "👍👍 ok"
        XCTAssertTrue(string.isMatch("ok$", options: []))
        XCTAssertEqual(string.getMatches("o.", options: []), ["ok"])
        XCTAssertEqual("🎉 a 🎉 b".getMatches("[ab]", options: []), ["a", "b"])
    }

    func testOutOfRangeOffsetsDoNotCrash() {
        let string = "abcdef"
        XCTAssertEqual(string[safe: 0], "a")
        XCTAssertEqual(string[safe: 5], "f")
        XCTAssertNil(string[safe: 6])
        XCTAssertNil(string[safe: -1])
        XCTAssertEqual(string.substring(4, length: 10), "ef")
        XCTAssertEqual(string.substring(10, length: 2), "")
        XCTAssertEqual(string.substring(-2, length: 5), "abc")
        XCTAssertEqual(string.substring(-5, length: 2), "")
        XCTAssertEqual(string.substring(1, length: 0), "")
        XCTAssertEqual(string.substring(1, length: 2), "bc")
        XCTAssertNil(string.indexOf("a", startIndex: 10))
        XCTAssertNil(string.indexOf("a", startIndex: -1))
        XCTAssertEqual(string.indexOf("e", startIndex: 2), 4)
        XCTAssertNil(string.indexOf("a", startIndex: 6))
        XCTAssertEqual("👍a👍b"[safe: 2], "👍")
        XCTAssertEqual("👍a👍b".substring(1, length: 2), "a👍")
    }
}
