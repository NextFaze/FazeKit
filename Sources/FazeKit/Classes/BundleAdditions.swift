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
    /// All underlying errors, in depth-first order. Includes NSUnderlyingErrorKey and NSMultipleUnderlyingErrorsKey.
    var allUnderlyingErrors: [NSError] {
        return self.underlyingErrors.flatMap { error -> [NSError] in
            let error = error as NSError
            return [error] + error.allUnderlyingErrors
        }
    }
}
