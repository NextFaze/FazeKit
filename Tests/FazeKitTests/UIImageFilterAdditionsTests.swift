//
//  UIImageFilterAdditionsTests.swift
//  FazeKit
//

import UIKit
import XCTest
import FazeKit

class UIImageFilterAdditionsTests: XCTestCase {
    // UIColor.ciColor raises an exception for colors that Core Image did not create.
    // These calls must accept ordinary UIKit colors.
    func testGeneratorsAcceptUIKitColors() {
        XCTAssertNotNil(UIImage.Generators.constantColor(inputColor: .red))
        XCTAssertNotNil(UIImage.Generators.checkerboard(inputColor0: .white, inputColor1: UIColor(white: 0, alpha: 1)))
        XCTAssertNotNil(UIImage.Generators.constantColor(inputColor: UIColor(hexString: "#336699")))
    }
}
