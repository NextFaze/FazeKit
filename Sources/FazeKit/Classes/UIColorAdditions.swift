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
// UIColorAdditions.swift
// Pods
//
// Created by Ricardo Santos on 30/11/2016.
//
//

import UIKit

public extension UIColor {
    var redInt: Int {
        return self.rgbaInt.r
    }
    
    var greenInt: Int {
        return self.rgbaInt.g
    }
    
    var blueInt: Int {
        return self.rgbaInt.b
    }
    
    var alphaInt: Int {
        return self.rgbaInt.a
    }
    
    var rgba: (r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat) {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        guard self.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else { return (0, 0, 0, 0) }
        return (red, green, blue, alpha)
    }
    
    /// Components from 0 to 255. Values are rounded, and extended-range values are clamped.
    var rgbaInt: (r: Int, g: Int, b: Int, a: Int) {
        let rgba = self.rgba
        return (UIColor.byte(rgba.r), UIColor.byte(rgba.g), UIColor.byte(rgba.b), UIColor.byte(rgba.a))
    }
    
    private static func byte(_ component: CGFloat) -> Int {
        return Int((min(max(component, 0), 1) * 255).rounded())
    }
    
    convenience init(redInt: Int, greenInt: Int, blueInt: Int, alpha: CGFloat) {
        self.init(red: CGFloat(redInt)/255.0, green: CGFloat(greenInt)/255.0, blue: CGFloat(blueInt)/255.0, alpha: alpha)
    }
    
    /// Creates a color from a hex string, with or without a leading "#".
    ///
    /// Accepts RGB, ARGB, RRGGBB and AARRGGBB, the same order as `hexStringARGB`.
    /// The `alpha` value multiplies the alpha in the string.
    // adapted from: https://gist.github.com/arshad/de147c42d7b3063ef7bc
    convenience init(hexString: String, alpha: Double = 1.0) {
        let hex = hexString.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int = UInt64()
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 4: // ARGB (16-bit)
            (a, r, g, b) = ((int >> 12) * 17, (int >> 8 & 0xF) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 1, 1, 0)
        }
        self.init(red: CGFloat(r) / 255, green: CGFloat(g) / 255, blue: CGFloat(b) / 255, alpha: CGFloat(a) / 255 * CGFloat(alpha))
    }
    
    var hexStringRGB: String {
        let rgbaInt = self.rgbaInt
        return String(format: "%02x%02x%02x", rgbaInt.r, rgbaInt.g, rgbaInt.b)
    }
    
    var hexStringARGB: String {
        let rgbaInt = self.rgbaInt
        return String(format: "%02x%02x%02x%02x", rgbaInt.a, rgbaInt.r, rgbaInt.g, rgbaInt.b)
    }
    
    var htmlStringRGB: String {
        return "#" + self.hexStringRGB
    }
    
    var htmlStringARGB: String {
        return "#" + self.hexStringARGB
    }
    
    convenience init(source: String, minBrightness: CGFloat = 0.66, maxBrightness: CGFloat = 1.0) {
        guard !source.isEmpty, let md5 = source.md5() else {
            self.init(red: 0, green: 0, blue: 0, alpha: 1)
            return
        }
        self.init(md5: md5, minBrightness: minBrightness, maxBrightness: maxBrightness)
    }
    
    convenience init(md5: String, minBrightness: CGFloat = 0.66, maxBrightness: CGFloat = 1.0) {
        let mid = md5.index(md5.startIndex, offsetBy: md5.count / 2)
        let firstHalf = md5[md5.startIndex..<mid]
        let secondHalf = md5[mid..<md5.endIndex]
        // hashValue is seeded per process, so use a stable hash to give the same color on every launch.
        let firstHash = Int(UIColor.stableHash(firstHalf) % 100)
        let secondHash = Int(UIColor.stableHash(secondHalf) % 100)
        let hue = CGFloat(firstHash) / 100.0
        let brightness: CGFloat = minBrightness + (maxBrightness - minBrightness) * CGFloat(secondHash) / 100.0
        self.init(hue: hue, saturation: 0.8, brightness: brightness, alpha: 1.0)
    }
    
    /// FNV-1a hash of the UTF-8 bytes. The result is the same in every process.
    private static func stableHash(_ string: Substring) -> UInt64 {
        var hash: UInt64 = 0xcbf29ce484222325
        for byte in string.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x100000001b3
        }
        return hash
    }
    
    class var random: UIColor {
        return UIColor(red: .random(in: 0...1), green: .random(in: 0...1), blue: .random(in: 0...1), alpha: 1.0)
    } 
    
    /// Add value to component ensuring the result is
    /// between 0 and 1
    /// https://www.advancedswift.com/lighter-and-darker-uicolor-swift
    func add(_ value: CGFloat, toComponent: CGFloat) -> CGFloat {
        return max(0, min(1, toComponent + value))
    }
    
    func makeColor(componentDelta: CGFloat) -> UIColor {
        var red: CGFloat = 0
        var blue: CGFloat = 0
        var green: CGFloat = 0
        var alpha: CGFloat = 0
        
        // Extract r,g,b,a components from the
        // current UIColor
        getRed(
            &red,
            green: &green,
            blue: &blue,
            alpha: &alpha
        )
        
        // Create a new UIColor modifying each component
        // by componentDelta, making the new UIColor either
        // lighter or darker.
        return UIColor(
            red: add(componentDelta, toComponent: red),
            green: add(componentDelta, toComponent: green),
            blue: add(componentDelta, toComponent: blue),
            alpha: alpha
        )
    }
    
    func lighter(componentDelta: CGFloat = 0.1) -> UIColor {
        return makeColor(componentDelta: componentDelta)
    }
    
    func darker(componentDelta: CGFloat = 0.1) -> UIColor {
        return makeColor(componentDelta: -1*componentDelta)
    }
}
