//
//  UIImageFilterAdditionsTests.swift
//  FazeKit
//

import UIKit
import XCTest
import FazeKit

class UIImageFilterAdditionsTests: XCTestCase {
    private func solidImage(_ color: UIColor, width: CGFloat = 8, height: CGFloat = 8) throws -> UIImage {
        return try XCTUnwrap(UIImage.coloredImage(color: color, size: CGSize(width: width, height: height)))
    }

    // UIColor.ciColor raises an exception for colors that Core Image did not create.
    // These calls must accept ordinary UIKit colors.
    func testGeneratorsAcceptUIKitColors() {
        XCTAssertNotNil(UIImage.Generators.constantColor(inputColor: .red))
        XCTAssertNotNil(UIImage.Generators.checkerboard(inputColor0: .white, inputColor1: UIColor(white: 0, alpha: 1)))
        XCTAssertNotNil(UIImage.Generators.constantColor(inputColor: UIColor(hexString: "#336699")))
    }

    // UIImage.ciImage is nil for an image from a CGImage, so filters must make their own CIImage.
    func testFiltersWorkOnCGImageBackedImages() throws {
        let red = try self.solidImage(.red)
        XCTAssertNil(red.ciImage)
        let inverted = try XCTUnwrap(red.filters.colorInvert())
        XCTAssertNotNil(inverted.cgImage)
        XCTAssertEqual(inverted.size, CGSize(width: 8, height: 8))
        XCTAssertEqual(UIImageAdditionsTests.pixel(of: inverted), [0, 255, 255, 255])
        XCTAssertNotNil(red.filters.sepiaTone())
        XCTAssertNotNil(red.filters.gaussianBlur(inputRadius: 2))
    }

    func testFiltersWithASecondImage() throws {
        let red = try self.solidImage(.red)
        let blue = try self.solidImage(.blue)
        let composite = try XCTUnwrap(red.filters.sourceOverCompositing(inputBackgroundImage: blue))
        XCTAssertEqual(UIImageAdditionsTests.pixel(of: composite), [255, 0, 0, 255])
    }

    func testFiltersApplyImageOrientation() throws {
        let image = try self.solidImage(.red, width: 4, height: 2)
        let rotated = UIImage(cgImage: try XCTUnwrap(image.cgImage), scale: 1, orientation: .right)
        XCTAssertEqual(rotated.size, CGSize(width: 2, height: 4))
        let output = try XCTUnwrap(rotated.filters.colorInvert())
        XCTAssertEqual(output.size, CGSize(width: 2, height: 4))
    }

    // Generators such as constantColor have no natural size. They are cropped to a finite size.
    func testInfiniteGeneratorsHaveAFiniteSize() throws {
        let constant = try XCTUnwrap(UIImage.Generators.constantColor(inputColor: .red))
        XCTAssertEqual(constant.size, UIImage.Generators.defaultSize)
        XCTAssertNotNil(constant.cgImage)
        XCTAssertEqual(UIImageAdditionsTests.pixel(of: constant), [255, 0, 0, 255])
        let small = try XCTUnwrap(UIImage.Generators.linearGradient(inputColor0: .red, inputColor1: .blue, size: CGSize(width: 10, height: 20)))
        XCTAssertEqual(small.size, CGSize(width: 10, height: 20))
    }

    func testFiniteGeneratorsAreRendered() throws {
        let qr = try XCTUnwrap(UIImage.Generators.qrCode(inputMessage: Data("FazeKit".utf8)))
        XCTAssertNotNil(qr.cgImage)
        XCTAssertGreaterThan(qr.size.width, 0)
    }
}
