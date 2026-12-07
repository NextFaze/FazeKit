//
//  DrawingAdditions.swift
//  FazeKit
//
//  Created by Shane Woolcock on 10/10/19.
//

import Foundation
import UIKit

public extension UIImage {
    /// Draws into a new bitmap context. The image has a scale of 1, so one point is one pixel.
    static func usingContext(size: CGSize = CGSize(width: 1, height: 1), execute: (CGContext) -> Void) -> UIImage? {
        guard size.width > 0, size.height > 0 else { return nil }
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        format.opaque = false
        if #available(iOS 12.0, *) {
            format.preferredRange = .standard
        }
        return UIGraphicsImageRenderer(size: size, format: format).image { rendererContext in
            execute(rendererContext.cgContext)
        }
    }
}

public extension CGContext {
    func pushed(execute: () -> Void) {
        UIGraphicsPushContext(self)
        defer { UIGraphicsPopContext() }
        execute()
    }
}

public extension CGPoint {
    func offsetBy(dx: CGFloat, dy: CGFloat) -> CGPoint {
        return CGPoint(x: x + dx, y: y + dy)
    }
}
