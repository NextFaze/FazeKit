//
//  EmailTests.swift
//  FazeKit_Tests
//
//  Created by Ric Santos on 27/7/2023.
//  Copyright © 2023 CocoaPods. All rights reserved.
//

import XCTest
import FazeKit

final class EmailTests: XCTestCase {
    func testTypoDomains() {
        XCTAssertEqual(EmailValidator.checkDomain("invalid@gmil.com"), .typo(suggestion: "invalid@gmail.com"))
        XCTAssertEqual(EmailValidator.checkDomain("invalid@ynail.com"), .typo(suggestion: "invalid@gmail.com"))
        XCTAssertEqual(EmailValidator.checkDomain("invalid@gmail.coom"), .typo(suggestion: "invalid@gmail.com"))
        XCTAssertEqual(EmailValidator.checkDomain("invalid@domain.coom.au"), .typo(suggestion: "invalid@domain.com.au"))
        XCTAssertEqual(EmailValidator.checkDomain("invalid@gmail.com.com"), .typo(suggestion: "invalid@gmail.com"))

        let typos = [
            "invalid@ayhoo.com",
            "invalid@gamali.com",
            "invalid@gamil.com",
            "invalid@gamail.com",
            "invalid@gmil.co",
            "invalid@gmil.com",
            "invalid@gmila.com",
            "invalid@gmile.com",
            "invalid@gmali.com",
            "invalid@gmill.com",
            "invalid@gmll.com",
            "invalid@gmakl.com",
            "invalid@gmil.com.br",
            "invalid@hotmqil.com",
            "invalid@hotmaiil.com",
            "invalid@outllok.com",
            "invalid@otmail.com",
            "invalid@ynail.com",
        ]
        for email in typos {
            guard case .typo = EmailValidator.checkDomain(email) else {
                XCTFail("🔥 Expected a typo for \(email)")
                continue
            }
        }
    }

    func testBlockedDomains() {
        for email in ["invalid@ovi.com", "invalid@example.com", "invalid@test.com"] {
            XCTAssertEqual(EmailValidator.checkDomain(email), .blocked, "🔥 Expected blocked for \(email)")
        }
    }

    func testValidDomains() {
        let validEmails = [
            "valid@yahoo.com",
            "valid@gmail.com",
            "valid@hotmail.com",
            "valid@microsoft.com",
            "valid@apple.com",
            "valid@qantas.com.au",
        ]
        for email in validEmails {
            XCTAssertEqual(EmailValidator.checkDomain(email), .valid, "🔥 Expected valid for \(email)")
        }
    }

    func testValidEmailAddress() throws {
        let valid = [
            "a@b.co",
            "first.last+tag@example.com",
            "someone@studio.design",
            "someone@my.photography",
            "someone@example.international",
        ]
        for email in valid {
            XCTAssertTrue(EmailValidator.isValid(email), "🔥 Expected valid: \(email)")
            XCTAssertTrue(EmailValidator.isValid(email, strict: false), "🔥 Expected valid (lax): \(email)")
        }

        let invalid = [
            "",
            "plainaddress",
            "@example.com",
            "someone@",
            "someone@example",
            "someone@example.c",
            "some one@example.com",
        ]
        for email in invalid {
            XCTAssertFalse(EmailValidator.isValid(email), "🔥 Expected invalid: \(email)")
        }
    }
}
