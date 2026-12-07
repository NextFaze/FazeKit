//
// Copyright 2016 NextFaze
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
// ProcessInfoAdditions.swift
// FazeKit
//
// Created by swoolcock on 16/08/2016.
//

import Foundation

private func compareVersion(_ lhs: [Int], _ rhs: [Int]) -> ComparisonResult {
    for (l, r) in zip(lhs, rhs) where l != r {
        return l < r ? .orderedAscending : .orderedDescending
    }
    return .orderedSame
}

private func compare(_ lhs: OperatingSystemVersion, _ rhs: (Int, Int, Int)) -> ComparisonResult {
    return compareVersion([lhs.majorVersion, lhs.minorVersion, lhs.patchVersion], [rhs.0, rhs.1, rhs.2])
}

private func compare(_ lhs: OperatingSystemVersion, _ rhs: (Int, Int)) -> ComparisonResult {
    return compareVersion([lhs.majorVersion, lhs.minorVersion], [rhs.0, rhs.1])
}

private func compare(_ lhs: OperatingSystemVersion, _ rhs: Int) -> ComparisonResult {
    return compareVersion([lhs.majorVersion], [rhs])
}

public func ==(lhs: OperatingSystemVersion, rhs: (Int, Int, Int)) -> Bool {
    return compare(lhs, rhs) == .orderedSame
}

public func !=(lhs: OperatingSystemVersion, rhs: (Int, Int, Int)) -> Bool {
    return compare(lhs, rhs) != .orderedSame
}

public func >(lhs: OperatingSystemVersion, rhs: (Int, Int, Int)) -> Bool {
    return compare(lhs, rhs) == .orderedDescending
}

public func <(lhs: OperatingSystemVersion, rhs: (Int, Int, Int)) -> Bool {
    return compare(lhs, rhs) == .orderedAscending
}

public func >=(lhs: OperatingSystemVersion, rhs: (Int, Int, Int)) -> Bool {
    return compare(lhs, rhs) != .orderedAscending
}

public func <=(lhs: OperatingSystemVersion, rhs: (Int, Int, Int)) -> Bool {
    return compare(lhs, rhs) != .orderedDescending
}

public func ==(lhs: OperatingSystemVersion, rhs: (Int, Int)) -> Bool {
    return compare(lhs, rhs) == .orderedSame
}

public func !=(lhs: OperatingSystemVersion, rhs: (Int, Int)) -> Bool {
    return compare(lhs, rhs) != .orderedSame
}

public func >(lhs: OperatingSystemVersion, rhs: (Int, Int)) -> Bool {
    return compare(lhs, rhs) == .orderedDescending
}

public func <(lhs: OperatingSystemVersion, rhs: (Int, Int)) -> Bool {
    return compare(lhs, rhs) == .orderedAscending
}

public func >=(lhs: OperatingSystemVersion, rhs: (Int, Int)) -> Bool {
    return compare(lhs, rhs) != .orderedAscending
}

public func <=(lhs: OperatingSystemVersion, rhs: (Int, Int)) -> Bool {
    return compare(lhs, rhs) != .orderedDescending
}

public func ==(lhs: OperatingSystemVersion, rhs: Int) -> Bool {
    return compare(lhs, rhs) == .orderedSame
}

public func !=(lhs: OperatingSystemVersion, rhs: Int) -> Bool {
    return compare(lhs, rhs) != .orderedSame
}

public func >(lhs: OperatingSystemVersion, rhs: Int) -> Bool {
    return compare(lhs, rhs) == .orderedDescending
}

public func <(lhs: OperatingSystemVersion, rhs: Int) -> Bool {
    return compare(lhs, rhs) == .orderedAscending
}

public func >=(lhs: OperatingSystemVersion, rhs: Int) -> Bool {
    return compare(lhs, rhs) != .orderedAscending
}

public func <=(lhs: OperatingSystemVersion, rhs: Int) -> Bool {
    return compare(lhs, rhs) != .orderedDescending
}
