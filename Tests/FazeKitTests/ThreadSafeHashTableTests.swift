//
//  ThreadSafeHashTableTests.swift
//  FazeKit
//

import XCTest
import FazeKit

class ThreadSafeHashTableTests: XCTestCase {
    private final class Item {
        let value: Int
        init(_ value: Int) { self.value = value }
    }

    func testAddRemoveAndQuery() {
        let table = ThreadSafeHashTable<Item>(weakObjects: false)
        let a = Item(1), b = Item(2), c = Item(3)
        table.add(a)
        table.add(contentsOf: [b, c])
        table.add(nil)
        XCTAssertEqual(table.count, 3)
        XCTAssertTrue(table.contains(a))
        XCTAssertFalse(table.contains(nil))
        XCTAssertTrue(table.contains(where: { $0.value == 2 }))
        XCTAssertTrue(table.first(where: { $0.value == 3 }) === c)
        XCTAssertNil(table.first(where: { $0.value == 4 }))

        table.remove(a)
        XCTAssertFalse(table.contains(a))
        table.remove(contentsOf: [b])
        XCTAssertEqual(table.allObjects.map { $0.value }, [3])
        table.removeAllObjects()
        XCTAssertEqual(table.count, 0)
    }

    func testWeakObjectsAreReleased() {
        let table = ThreadSafeHashTable<Item>(weakObjects: true)
        autoreleasepool {
            let item = Item(1)
            table.add(item)
            XCTAssertEqual(table.allObjects.count, 1)
        }
        XCTAssertTrue(table.allObjects.isEmpty)
    }

    func testConcurrentAdds() {
        let table = ThreadSafeHashTable<Item>(weakObjects: false)
        let items = (0..<1000).map { Item($0) }
        DispatchQueue.concurrentPerform(iterations: items.count) { index in
            table.add(items[index])
            _ = table.count
        }
        XCTAssertEqual(table.count, 1000)
    }
}

class NSLockAdditionsTests: XCTestCase {
    func testLockAndExecuteRunsTheBlock() {
        let lock = NSLock()
        var ran = false
        XCTAssertTrue(lock.lockAndExecute { ran = true })
        XCTAssertTrue(ran)
        XCTAssertTrue(lock.try(), "The lock must be released after the block")
        lock.unlock()
    }

    func testLockAndExecuteTimesOut() {
        let lock = NSLock()
        lock.lock()
        defer { lock.unlock() }
        var ran = false
        let start = Date()
        XCTAssertFalse(lock.lockAndExecute(timeout: 0.05) { ran = true })
        XCTAssertFalse(ran)
        XCTAssertGreaterThanOrEqual(Date().timeIntervalSince(start), 0.04)
    }
}
