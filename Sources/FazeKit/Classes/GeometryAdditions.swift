//
//  GeometryAdditions.swift
//  FazeKit
//

import UIKit

public extension UIEdgeInsets {
    /// Insets with the same value on all four edges.
    init(equal inset: CGFloat) {
        self.init(top: inset, left: inset, bottom: inset, right: inset)
    }
    
    /// Insets with one value for the left and right edges, and one for the top and bottom edges.
    init(horizontal: CGFloat, vertical: CGFloat) {
        self.init(top: vertical, left: horizontal, bottom: vertical, right: horizontal)
    }
}

public extension NSDirectionalEdgeInsets {
    /// Insets with the same value on all four edges.
    init(equal inset: CGFloat) {
        self.init(top: inset, leading: inset, bottom: inset, trailing: inset)
    }
    
    /// Insets with one value for the leading and trailing edges, and one for the top and bottom edges.
    init(horizontal: CGFloat, vertical: CGFloat) {
        self.init(top: vertical, leading: horizontal, bottom: vertical, trailing: horizontal)
    }
}
