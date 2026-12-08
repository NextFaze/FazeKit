//
//  NSAttributedStringAdditionsTests.swift
//  FazeKit
//

import UIKit
import XCTest
import FazeKit

class NSAttributedStringAdditionsTests: XCTestCase {
    func testTrimmingKeepsEmoji() {
        let string = NSAttributedString(string: " 👍 ")
        XCTAssertEqual(string.trimmingCharacters(in: .whitespaces).string, "👍")
        XCTAssertEqual(NSAttributedString(string: "\n👨‍👩‍👧 hi 🎉\n ").trimmingCharacters(in: .whitespacesAndNewlines).string, "👨‍👩‍👧 hi 🎉")
    }

    func testTrimmingKeepsAttributes() {
        let string = NSMutableAttributedString(string: "  ab  ")
        string.addAttribute(.foregroundColor, value: UIColor.red, range: NSRange(location: 2, length: 1))
        let trimmed = string.trimmingCharacters(in: .whitespaces)
        XCTAssertEqual(trimmed.string, "ab")
        XCTAssertEqual(trimmed.attribute(.foregroundColor, at: 0, effectiveRange: nil) as? UIColor, .red)
        XCTAssertNil(trimmed.attribute(.foregroundColor, at: 1, effectiveRange: nil))
    }

    func testTrimmingEdgeCases() {
        XCTAssertEqual(NSAttributedString(string: "   ").trimmingCharacters(in: .whitespaces).string, "")
        XCTAssertEqual(NSAttributedString(string: "").trimmingCharacters(in: .whitespaces).string, "")
        XCTAssertEqual(NSAttributedString(string: "abc").trimmingCharacters(in: .whitespaces).string, "abc")
        XCTAssertEqual(NSAttributedString(string: "xxaxx").trimmingCharacters(in: CharacterSet(charactersIn: "x")).string, "a")
    }

    func testJoined() {
        let parts = [NSAttributedString(string: "a"), NSAttributedString(string: "b"), NSAttributedString(string: "c")]
        XCTAssertEqual(parts.joined().string, "a,b,c")
        XCTAssertEqual(parts.joined(separator: " / ").string, "a / b / c")
        XCTAssertEqual([NSAttributedString]().joined().string, "")
    }

    func testSubStringPairs() {
        let string = NSMutableAttributedString(string: "Try 👍 Pro free",
                                               attributes: [.foregroundColor: UIColor.black],
                                               subStringPairs: [("Pro", [.foregroundColor: UIColor.red]),
                                                                ("missing", [.foregroundColor: UIColor.blue]),
                                                                ("", [.foregroundColor: UIColor.blue])])
        XCTAssertEqual(string.string, "Try 👍 Pro free")
        let proLocation = (string.string as NSString).range(of: "Pro").location
        XCTAssertEqual(string.attribute(.foregroundColor, at: proLocation, effectiveRange: nil) as? UIColor, .red)
        XCTAssertEqual(string.attribute(.foregroundColor, at: proLocation + 3, effectiveRange: nil) as? UIColor, .black)
        XCTAssertEqual(string.attribute(.foregroundColor, at: 0, effectiveRange: nil) as? UIColor, .black)
    }
}
