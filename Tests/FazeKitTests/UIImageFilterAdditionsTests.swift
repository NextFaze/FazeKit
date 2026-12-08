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

    // Runs every filter that needs no arguments, to catch a filter name or key that Core Image rejects.
    func testFiltersWithDefaultArguments() throws {
        let image = try self.solidImage(.orange, width: 32, height: 32)
        let filters: [(String, (ImageFilters) -> UIImage?)] = [
            ("bicubicScaleTransform", { $0.bicubicScaleTransform() }),
            ("bloom", { $0.bloom() }),
            ("bokehBlur", { $0.bokehBlur() }),
            ("boxBlur", { $0.boxBlur() }),
            ("colorControls", { $0.colorControls() }),
            ("colorInvert", { $0.colorInvert() }),
            ("colorMonochrome", { $0.colorMonochrome() }),
            ("colorPosterize", { $0.colorPosterize() }),
            ("comicEffect", { $0.comicEffect() }),
            ("discBlur", { $0.discBlur() }),
            ("edges", { $0.edges() }),
            ("edgeWork", { $0.edgeWork() }),
            ("exposureAdjust", { $0.exposureAdjust() }),
            ("gammaAdjust", { $0.gammaAdjust() }),
            ("gaussianBlur", { $0.gaussianBlur() }),
            ("gloom", { $0.gloom() }),
            ("heightFieldFromMask", { $0.heightFieldFromMask() }),
            ("highlightShadowAdjust", { $0.highlightShadowAdjust() }),
            ("hueAdjust", { $0.hueAdjust() }),
            ("lanczosScaleTransform", { $0.lanczosScaleTransform() }),
            ("linearToSRGBToneCurve", { $0.linearToSRGBToneCurve() }),
            ("lineOverlay", { $0.lineOverlay() }),
            ("maskToAlpha", { $0.maskToAlpha() }),
            ("maximumComponent", { $0.maximumComponent() }),
            ("medianFilter", { $0.medianFilter() }),
            ("minimumComponent", { $0.minimumComponent() }),
            ("morphologyGradient", { $0.morphologyGradient() }),
            ("morphologyMaximum", { $0.morphologyMaximum() }),
            ("morphologyMinimum", { $0.morphologyMinimum() }),
            ("motionBlur", { $0.motionBlur() }),
            ("noiseReduction", { $0.noiseReduction() }),
            ("photoEffectChrome", { $0.photoEffectChrome() }),
            ("photoEffectFade", { $0.photoEffectFade() }),
            ("photoEffectInstant", { $0.photoEffectInstant() }),
            ("photoEffectMono", { $0.photoEffectMono() }),
            ("photoEffectNoir", { $0.photoEffectNoir() }),
            ("photoEffectProcess", { $0.photoEffectProcess() }),
            ("photoEffectTonal", { $0.photoEffectTonal() }),
            ("photoEffectTransfer", { $0.photoEffectTransfer() }),
            ("sepiaTone", { $0.sepiaTone() }),
            ("sharpenLuminance", { $0.sharpenLuminance() }),
            ("srgbToneCurveToLinear", { $0.srgbToneCurveToLinear() }),
            ("straightenFilter", { $0.straightenFilter() }),
            ("thermal", { $0.thermal() }),
            ("unsharpMask", { $0.unsharpMask() }),
            ("vibrance", { $0.vibrance() }),
            ("vignette", { $0.vignette() }),
            ("xray", { $0.xray() }),
        ]
        for (name, filter) in filters {
            let output = filter(image.filters)
            XCTAssertNotNil(output, "🔥 \(name) returned nil")
            XCTAssertNotNil(output?.cgImage, "🔥 \(name) is not CGImage-backed")
        }
    }
}
