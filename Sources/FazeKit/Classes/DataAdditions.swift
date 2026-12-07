//
//  DataAdditions.swift
//  FazeKit
//
//  Created by Shane Woolcock on 2/10/19.
//

import Foundation
import CryptoKit

public extension Data {
    /// Returns the MD5 digest as a lowercase hex string. MD5 is not secure: do not use it for security.
    func md5() -> String {
        return Insecure.MD5.hash(data: self).map { String(format: "%02x", $0) }.joined()
    }
    
    func hex() -> String {
        return self.map { String(format: "%02x", $0) }.joined()
    }
}

public extension Data {
    /// Returns a Base-64 URL-safe encoded string.
    ///
    /// - parameter options: The options to use for the encoding. Default value is `[]`.
    /// - returns: The Base-64 URL-safe encoded string.
    func base64URLEncodedString(options: Data.Base64EncodingOptions = []) -> String {
        base64EncodedString(options: options)
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "=", with: "")
    }
    
    /// Initialize a `Data` from a Base-64 URL encoded String using the given options.
    ///
    /// Returns nil when the input is not recognized as valid Base-64.
    /// - parameter base64URLString: The string to parse.
    /// - parameter options: Encoding options. Default value is `[]`.
    init?(base64URLEncoded base64URLString: String, options: Data.Base64DecodingOptions = []) {
        var base64Encoded = base64URLString
            .replacingOccurrences(of: "_", with: "/")
            .replacingOccurrences(of: "-", with: "+")
        
        // Pad the string with "=" signs until the string's length is a multiple of 4.
        while !base64Encoded.count.isMultiple(of: 4) {
            base64Encoded.append("=")
        }
        
        self.init(base64Encoded: base64Encoded, options: options)
    }
}
