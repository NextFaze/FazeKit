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

    // The local part can contain ".coom" or ".com.com". Only the domain is checked.
    func testLocalPartIsNotChanged() {
        XCTAssertEqual(EmailValidator.checkDomain("j.coombs@gmail.com"), .valid)
        XCTAssertEqual(EmailValidator.checkDomain("me.com.com@gmail.com"), .valid)
        XCTAssertEqual(EmailValidator.checkDomain("j.coombs@gmil.com"), .typo(suggestion: "j.coombs@gmail.com"))
        XCTAssertEqual(EmailValidator.checkDomain("someone@mail.coombe.com"), .valid)
    }

    func testDomainCaseIsIgnored() {
        XCTAssertEqual(EmailValidator.checkDomain("Someone@GMIL.COM"), .typo(suggestion: "Someone@gmail.com"))
        XCTAssertEqual(EmailValidator.checkDomain("Someone@Gmail.Com"), .valid)
        XCTAssertEqual(EmailValidator.checkDomain("someone@Example.com"), .blocked)
    }

    func testWhitespaceIsIgnored() {
        XCTAssertEqual(EmailValidator.checkDomain(" someone@gmil.com \n"), .typo(suggestion: "someone@gmail.com"))
        XCTAssertTrue(EmailValidator.isValid("someone@example.com "))
        XCTAssertTrue(EmailValidator.isValid(" someone@example.com", strict: false))
    }

    func testCombinedTypos() {
        XCTAssertEqual(EmailValidator.checkDomain("someone@gmil.coom"), .typo(suggestion: "someone@gmail.com"))
        XCTAssertEqual(EmailValidator.checkDomain("someone@yahoo.com.com.com"), .typo(suggestion: "someone@yahoo.com"))
    }

    // These typos are not in the fixed list. The edit-distance check finds them.
    func testTyposOneEditFromPopularDomain() {
        let typos = [
            "someone@gmail.cim": "someone@gmail.com",
            "someone@gmajl.com": "someone@gmail.com",
            "someone@yahop.com": "someone@yahoo.com",
            "someone@hotmaul.com": "someone@hotmail.com",
            "someone@outlool.com": "someone@outlook.com",
            "someone@iclod.com": "someone@icloud.com",
            "someone@icluod.com": "someone@icloud.com",
            "someone@googlemial.com": "someone@googlemail.com",
            "someone@yahoo.co.ul": "someone@yahoo.co.uk",
        ]
        for (email, suggestion) in typos {
            XCTAssertEqual(EmailValidator.checkDomain(email), .typo(suggestion: suggestion), "🔥 \(email)")
        }
    }

    func testRealDomainsNearPopularDomainsAreValid() {
        let valid = [
            "someone@mail.com",
            "someone@email.com",
            "someone@ymail.com",
            "someone@cloud.com",
            "someone@wahoo.com",
            "someone@yahoo.com.ar",
            "someone@me.com",
            "someone@mac.com",
            "someone@aol.com",
            "someone@aim.com",
            "someone@gmx.com",
            "someone@hotmail.co.uk",
            "someone@hotmail.ca",
            "someone@yahoo.ca",
            "someone@outlook.fr",
        ]
        for email in valid {
            XCTAssertEqual(EmailValidator.checkDomain(email), .valid, "🔥 \(email)")
        }
    }

    func testAllowedDomains() {
        XCTAssertEqual(EmailValidator.checkDomain("someone@hotmall.com"), .typo(suggestion: "someone@hotmail.com"))
        XCTAssertEqual(EmailValidator.checkDomain("someone@hotmall.com", allowedDomains: ["hotmall.com"]), .valid)
        XCTAssertEqual(EmailValidator.checkDomain("someone@test.com", allowedDomains: ["test.com"]), .valid)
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

    func testStrictPatternRejectsBadDotsAndHyphens() {
        let invalid = [
            "a@..com",
            "a@x..com",
            "a@-x.com",
            "a@x-.com",
            ".a@x.com",
            "a.@x.com",
            "a..b@x.com",
            "a@b@c.com",
        ]
        for email in invalid {
            XCTAssertFalse(EmailValidator.isValid(email), "🔥 Expected invalid: \(email)")
        }
        XCTAssertTrue(EmailValidator.isValid("o'brien@example.com"))
        XCTAssertTrue(EmailValidator.isValid("a@sub.domain-name.co.uk"))
        XCTAssertTrue(EmailValidator.isValid("A.B@X.COM"))
    }

    func testLaxPattern() {
        for email in ["a@b@c.com", "a b@c.com", "a@b c.com", "a@b.c", "a@b"] {
            XCTAssertFalse(EmailValidator.isValid(email, strict: false), "🔥 Expected invalid (lax): \(email)")
        }
        for email in ["josé@bücher.de", "用户@例子.广告", "a+b@c.co"] {
            XCTAssertTrue(EmailValidator.isValid(email, strict: false), "🔥 Expected valid (lax): \(email)")
        }
        XCTAssertFalse(EmailValidator.isValid("josé@bücher.de"), "🔥 Strict should reject non-ASCII addresses")
    }

    // The deprecated ResourceUtils functions forward to EmailValidator, so apps on 3.x still compile.
    @available(*, deprecated)
    func testDeprecatedResourceUtilsShims() {
        XCTAssertTrue(ResourceUtils.isValidEmailAddress("someone@example.com"))
        XCTAssertFalse(ResourceUtils.isValidEmailAddress("a..b@example.com"))
        XCTAssertTrue(ResourceUtils.isValidEmailAddress("josé@bücher.de", stricterFilter: false))
        XCTAssertTrue(ResourceUtils.isInvalidEmailDomain(emailAddress: "someone@gmil.com"))
        XCTAssertFalse(ResourceUtils.isInvalidEmailDomain(emailAddress: "someone@gmail.com"))
        let typo = ResourceUtils.isInvalidEmailDomainWithSuggestion(emailAddress: "someone@gmil.com")
        XCTAssertTrue(typo.0)
        XCTAssertEqual(typo.1, "someone@gmail.com")
        let blocked = ResourceUtils.isInvalidEmailDomainWithSuggestion(emailAddress: "someone@example.com")
        XCTAssertTrue(blocked.0)
        XCTAssertNil(blocked.1)
        let valid = ResourceUtils.isInvalidEmailDomainWithSuggestion(emailAddress: "someone@gmail.com")
        XCTAssertFalse(valid.0)
        XCTAssertNil(valid.1)
    }
}
