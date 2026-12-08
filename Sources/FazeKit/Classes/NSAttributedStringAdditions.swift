//
//  NSAttributedStringAdditions.swift
//  FazeKit
//
//  Created by Shane Woolcock on 10/10/19.
//

import Foundation

public extension NSAttributedString {
    func height(withConstrainedWidth width: CGFloat) -> CGFloat {
        let constraintRect = CGSize(width: width, height: .greatestFiniteMagnitude)
        let boundingBox = boundingRect(with: constraintRect, options: .usesLineFragmentOrigin, context: nil)
        
        return ceil(boundingBox.height)
    }
    
    func width(withConstrainedHeight height: CGFloat) -> CGFloat {
        let constraintRect = CGSize(width: .greatestFiniteMagnitude, height: height)
        let boundingBox = boundingRect(with: constraintRect, options: .usesLineFragmentOrigin, context: nil)
        
        return ceil(boundingBox.width)
    }
    
    /// Returns a copy without the leading and trailing characters in the set. Attributes are kept.
    func trimmingCharacters(in characterSet: CharacterSet) -> NSAttributedString {
        let string = self.string as NSString
        let inverted = characterSet.inverted
        let first = string.rangeOfCharacter(from: inverted)
        guard first.location != NSNotFound else { return NSAttributedString() }
        let last = string.rangeOfCharacter(from: inverted, options: .backwards)
        let range = NSRange(location: first.location, length: NSMaxRange(last) - first.location)
        return self.attributedSubstring(from: range)
    }
}

public extension Array where Element: NSAttributedString {
    func joined(separator: String = ",") -> NSAttributedString {
        return self.joined(attributedSeparator: NSAttributedString(string: separator))
    }
    
    func joined(attributedSeparator: NSAttributedString) -> NSAttributedString {
        guard !self.isEmpty else { return NSAttributedString() }
        let attr = NSMutableAttributedString()
        for (offset, element) in self.enumerated() {
            if offset > 0 {
                attr.append(attributedSeparator)
            }
            attr.append(element)
        }
        return attr
    }
}

public extension NSMutableAttributedString {
    /// Creates a string with base attributes, then adds extra attributes to the first match of each substring.
    /// A substring that is not in the string is skipped.
    ///
    ///     NSMutableAttributedString(string: "Try Pro free",
    ///                               attributes: [.font: regular],
    ///                               subStringPairs: [("Pro", [.font: bold])])
    convenience init(string: String, attributes: [NSAttributedString.Key: Any], subStringPairs: [(string: String, attributes: [NSAttributedString.Key: Any])]) {
        self.init(string: string, attributes: attributes)
        for pair in subStringPairs where !pair.string.isEmpty {
            let range = (string as NSString).range(of: pair.string)
            guard range.location != NSNotFound else { continue }
            self.addAttributes(pair.attributes, range: range)
        }
    }
}
