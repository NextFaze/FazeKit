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
// StringAdditions.swift
// FazeKit
//
// Created by swoolcock on 12/08/2016.
//

// gist: https://gist.github.com/albertbori/0faf7de867d96eb83591
// stackoverflow: http://stackoverflow.com/questions/27570910/swift-fast-low-level-string-lastindexof
import Foundation
import UIKit

public extension String {
    @available(*, deprecated, message: "Use replacingOccurrences(of:, with:) instead")
    func replace(_ target: String, withString: String) -> String {
        return self.replacingOccurrences(of: target, with: withString, options: NSString.CompareOptions.literal, range: nil)
    }
    
    /// The character at an offset. Traps when the offset is out of range, the same as an Array.
    subscript(i: Int) -> Character {
        guard let character = self[safe: i] else {
            preconditionFailure("String index \(i) is out of range for a string of \(self.count) characters")
        }
        return character
    }
    
    /// The character at an offset, or nil when the offset is out of range.
    subscript(safe i: Int) -> Character? {
        guard i >= 0, let index = self.index(self.startIndex, offsetBy: i, limitedBy: self.endIndex), index < self.endIndex else { return nil }
        return self[index]
    }
    
    /// The characters from `startIndex` for `length` characters. The range is clamped to the string,
    /// so an out-of-range start or length gives a shorter string, or an empty one.
    func substring(_ startIndex: Int, length: Int) -> String {
        let clampedLength = length + min(0, startIndex)
        guard clampedLength > 0 else { return "" }
        let start = self.index(self.startIndex, offsetBy: max(0, startIndex), limitedBy: self.endIndex) ?? self.endIndex
        let end = self.index(start, offsetBy: clampedLength, limitedBy: self.endIndex) ?? self.endIndex
        return String(self[start..<end])
    }
    
    func indexOf(_ target: String) -> Int? {
        guard let range = self.range(of: target) else { return nil }
        return self.distance(from: self.startIndex, to: range.lowerBound)
    }
    
    /// The offset of the first match at or after `startIndex`, or nil when there is no match
    /// or `startIndex` is out of range.
    func indexOf(_ target: String, startIndex: Int) -> Int? {
        guard startIndex >= 0, let startRange = self.index(self.startIndex, offsetBy: startIndex, limitedBy: self.endIndex) else { return nil }
        guard let range = self.range(of: target, options: NSString.CompareOptions.literal, range: startRange..<self.endIndex)
            else { return nil }
        return self.distance(from: self.startIndex, to: range.lowerBound)
    }
    
    func lastIndexOf(_ target: String) -> Int? {
        guard let range: Range<Index> = self.range(of: target, options: .backwards) else { return nil }
        return self.distance(from: self.startIndex, to: range.lowerBound)
    }
    
    func isMatch(_ regex: String, options: NSRegularExpression.Options) -> Bool {
        do {
            let exp = try NSRegularExpression(pattern: regex, options: options)
            return exp.numberOfMatches(in: self, options: [], range: NSRange(location: 0, length: self.utf16.count)) > 0
        } catch {
            return false
        }
    }
    
    func getMatches(_ regex: String, options: NSRegularExpression.Options) -> [String] {
        do {
            let exp = try NSRegularExpression(pattern: regex, options: options)
            let nsString = self as NSString
            let results = exp.matches(in: self, options: [], range: NSRange(location: 0, length: self.utf16.count))
            return results.map{nsString.substring(with: $0.range)}
        } catch {
            return []
        }
    }
    
    func trim() -> String {
        return self.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
    }
    
    func md5(encoding: String.Encoding = .utf8) -> String? {
        return self.data(using: encoding)?.md5()
    }
    
    func hex(encoding: String.Encoding = .utf8) -> String? {
        return self.data(using: encoding)?.hex()
    }
}

public extension String {
    // https://stackoverflow.com/a/30450559
    func height(withConstrainedWidth width: CGFloat, font: UIFont) -> CGFloat {
        let constraintRect = CGSize(width: width, height: .greatestFiniteMagnitude)
        let boundingBox = self.boundingRect(with: constraintRect, options: .usesLineFragmentOrigin, attributes: [.font: font], context: nil)
        
        return ceil(boundingBox.height)
    }
    
    func width(withConstrainedHeight height: CGFloat, font: UIFont) -> CGFloat {
        let constraintRect = CGSize(width: .greatestFiniteMagnitude, height: height)
        let boundingBox = self.boundingRect(with: constraintRect, options: .usesLineFragmentOrigin, attributes: [.font: font], context: nil)
        
        return ceil(boundingBox.width)
    }
}
