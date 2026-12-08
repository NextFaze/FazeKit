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
    
    public static func fileExistsInMainBundle(_ filename: String, ofType fileExtension: String) -> Bool {
        return Bundle.main.path(forResource: filename, ofType: fileExtension) != nil
    }
    
    public static func arrayFromFile(_ filename: String) -> [String]? {
        let shortened = (filename as NSString).deletingPathExtension
        let fileExtension = (filename as NSString).pathExtension
        guard let path = Bundle.main.path(forResource: shortened, ofType: fileExtension) else { return nil }
        do {
            let contents = try String(contentsOfFile: path)
            return contents.components(separatedBy: "\n")
        } catch {
            print(error)
        }
        return nil
    }
}
