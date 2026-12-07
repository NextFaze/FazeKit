//
//  UIImageAdditionsTests.swift
//  FazeKit
//

import UIKit
import XCTest
import FazeKit

class UIImageAdditionsTests: XCTestCase {
    func testColoredImageSizeAndColor() throws {
        let image = try XCTUnwrap(UIImage.coloredImage(color: .red, size: CGSize(width: 4, height: 3)))
        XCTAssertEqual(image.scale, 1)
        XCTAssertEqual(image.cgImage?.width, 4)
        XCTAssertEqual(image.cgImage?.height, 3)
        XCTAssertEqual(UIImageAdditionsTests.pixel(of: image), [255, 0, 0, 255])
    }

    func testColoredImageDefaultsToOnePixel() throws {
        let image = try XCTUnwrap(UIImage.coloredImage(color: .blue))
        XCTAssertEqual(image.cgImage?.width, 1)
        XCTAssertEqual(image.cgImage?.height, 1)
    }

    func testUsingContextRejectsEmptySize() {
        XCTAssertNil(UIImage.usingContext(size: .zero) { _ in })
    }

    /// Returns the RGBA bytes of the top-left pixel.
    static func pixel(of image: UIImage) -> [UInt8] {
        var bytes = [UInt8](repeating: 0, count: 4)
        let context = CGContext(data: &bytes, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                                space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        if let cgImage = image.cgImage {
            context?.draw(cgImage, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        }
        return bytes
    }
}
