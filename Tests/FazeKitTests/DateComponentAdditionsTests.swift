//
//  DateComponentAdditionsTests.swift
//  FazeKit
//

import XCTest
import FazeKit

class DateComponentAdditionsTests: XCTestCase {
    private let earlier = DateComponents(year: 2024, month: 5, day: 8, hour: 9, minute: 30, second: 0)
    private let later = DateComponents(year: 2024, month: 5, day: 8, hour: 10, minute: 0, second: 0)

    func testCompareUsesFoundationOrdering() {
        XCTAssertEqual(self.earlier.compare(self.later), .orderedAscending)
        XCTAssertEqual(self.later.compare(self.earlier), .orderedDescending)
        XCTAssertEqual(self.earlier.compare(self.earlier), .orderedSame)
    }

    func testComparisonOperators() {
        XCTAssertTrue(self.earlier < self.later)
        XCTAssertFalse(self.earlier > self.later)
        XCTAssertTrue(self.later > self.earlier)
        XCTAssertFalse(self.later < self.earlier)
        XCTAssertTrue(self.earlier <= self.later)
        XCTAssertFalse(self.earlier >= self.later)
        XCTAssertTrue(self.earlier <= self.earlier)
        XCTAssertTrue(self.earlier >= self.earlier)
    }
}
