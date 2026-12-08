//
//  ResourceUtils.swift
//  FazeKit
//
//  Created by Shane Woolcock on 27/9/19.
//

import Foundation
import UIKit

public enum FileType {
    case png
    case jpg
    case video
    case pdf
    case plist
    case json
    case text
    case unknown
    
    init(extension: String) {
        switch `extension` {
        case "pdf":
            self = .pdf
        case "jpg":
            self = .jpg
        case "png":
            self = .png
        case "mov", "m4v", "avi", "mp4", "mpg", "mpeg":
            self = .video
        case "plist":
            self = .plist
        case "txt":
            self = .text
        case "json":
            self = .json
        default:
            self = .unknown
        }
    }
}

public struct ResourceUtils {
    public static func determineFileType(filename: String) -> FileType {
        let ext = (filename as NSString).pathExtension.lowercased()
        return FileType(extension: ext)
    }
    
    public static func fileExistsInMainBundle(_ filename: String, ofType fileExtension: String, bundle: Bundle = .main) -> Bool {
        return bundle.path(forResource: filename, ofType: fileExtension) != nil
    }
    
    /// The lines of a UTF-8 text file in a bundle, or nil when the file is missing or cannot be read.
    public static func arrayFromFile(_ filename: String, bundle: Bundle = .main) -> [String]? {
        let shortened = (filename as NSString).deletingPathExtension
        let fileExtension = (filename as NSString).pathExtension
        guard let path = bundle.path(forResource: shortened, ofType: fileExtension) else { return nil }
        do {
            let contents = try String(contentsOfFile: path, encoding: .utf8)
            return contents.components(separatedBy: "\n")
        } catch {
            print(error)
        }
        return nil
    }
}

// MARK: - Deprecated email checks

public extension ResourceUtils {
    @available(*, deprecated, message: "Use EmailValidator.isValid(_:strict:) instead")
    static func isValidEmailAddress(_ emailAddress: String, stricterFilter: Bool = true) -> Bool {
        return EmailValidator.isValid(emailAddress, strict: stricterFilter)
    }
    
    @available(*, deprecated, message: "Use EmailValidator.checkDomain(_:) instead")
    static func isInvalidEmailDomain(emailAddress: String) -> Bool {
        return EmailValidator.checkDomain(emailAddress) != .valid
    }
    
    /// Returns (true, suggestion) for a typo, (true, nil) for a blocked domain, and (false, nil) otherwise.
    @available(*, deprecated, message: "Use EmailValidator.checkDomain(_:) instead")
    static func isInvalidEmailDomainWithSuggestion(emailAddress: String) -> (Bool, String?) {
        switch EmailValidator.checkDomain(emailAddress) {
        case .valid:
            return (false, nil)
        case .typo(let suggestion):
            return (true, suggestion)
        case .blocked:
            return (true, nil)
        }
    }
}
