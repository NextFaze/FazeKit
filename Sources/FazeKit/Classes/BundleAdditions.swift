//
//  BundleAdditions.swift
//  FazeKit
//

import Foundation

public extension Bundle {
    /// CFBundleShortVersionString, for example "1.4.2". Empty when the key is missing.
    var shortVersionString: String {
        return self.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }
    
    /// CFBundleVersion, for example "312". Empty when the key is missing.
    var buildVersionString: String {
        return self.object(forInfoDictionaryKey: kCFBundleVersionKey as String) as? String ?? ""
    }
    
    /// CFBundleVersion as an integer. 0 when the key is missing or is not an integer.
    var buildNumber: Int {
        return Int(self.buildVersionString) ?? 0
    }
    
    /// The version string and the build number.
    func getVersionAndBuild() -> (String, Int) {
        return (self.shortVersionString, self.buildNumber)
    }
}

public extension NSError {
    /// All underlying errors, in depth-first order. Includes NSMultipleUnderlyingErrorsKey on iOS 14.5 and later.
    var allUnderlyingErrors: [NSError] {
        let direct: [NSError]
        if #available(iOS 14.5, macOS 11.3, *) {
            direct = self.underlyingErrors.map { $0 as NSError }
        } else if let underlying = self.userInfo[NSUnderlyingErrorKey] as? NSError {
            direct = [underlying]
        } else {
            direct = []
        }
        return direct.flatMap { [$0] + $0.allUnderlyingErrors }
    }
}
