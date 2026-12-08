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

    func testAddAndSubtract() {
        let a = DateComponents(day: 1, hour: 2)
        let b = DateComponents(month: 3, hour: 4)
        let sum = a + b
        XCTAssertEqual(sum.day, 1)
        XCTAssertEqual(sum.month, 3)
        XCTAssertEqual(sum.hour, 6)
        XCTAssertNil(sum.year)
        let difference = a - b
        XCTAssertEqual(difference.day, 1)
        XCTAssertEqual(difference.month, -3)
        XCTAssertEqual(difference.hour, -2)
        XCTAssertNil(difference.minute)
    }

    func testMultiplyAndDivide() {
        let components = DateComponents(hour: 3, minute: 10)
        XCTAssertEqual((components * 2).hour, 6)
        XCTAssertEqual((2 * components).minute, 20)
        XCTAssertEqual((components / 2).hour, 1)
        XCTAssertEqual((components / 2).minute, 5)
        XCTAssertNil((components * 2).day)
    }

    func testPortionInitialisers() {
        let source = DateComponents(year: 2024, month: 5, day: 8, hour: 9, minute: 30, second: 15, nanosecond: 7)
        let date = DateComponents(datePortion: source)
        XCTAssertEqual(date, DateComponents(year: 2024, month: 5, day: 8))
        let time = DateComponents(timePortion: source)
        XCTAssertEqual(time, DateComponents(hour: 9, minute: 30, second: 15))
        XCTAssertEqual(DateComponents(timePortion: source, includeSeconds: false, includeNanoseconds: true),
                       DateComponents(hour: 9, minute: 30, nanosecond: 7))
        XCTAssertEqual(DateComponents(datePortion: source, timePortion: source),
                       DateComponents(year: 2024, month: 5, day: 8, hour: 9, minute: 30, second: 15))
    }

    func testComparePortions() {
        let morning = DateComponents(year: 2024, month: 5, day: 8, hour: 9)
        let evening = DateComponents(year: 2024, month: 5, day: 8, hour: 21)
        XCTAssertEqual(morning.compareDatePortion(evening), .orderedSame)
        XCTAssertEqual(morning.compareTimePortion(evening), .orderedAscending)
        XCTAssertEqual(evening.compareTimePortion(morning), .orderedDescending)
    }
}
