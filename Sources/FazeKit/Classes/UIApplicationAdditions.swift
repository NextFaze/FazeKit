//
//  UIApplicationAdditions.swift
//  FazeKit
//
//  Created by Shane Woolcock on 3/10/19.
//

import Foundation
import UIKit

public extension UIApplication {
    static var appVersionString: String {
        return Bundle.main.shortVersionString
    }
    
    static var appBuildString: String {
        return Bundle.main.buildVersionString
    }
    
    static var appBuildNumber: Int {
        return Bundle.main.buildNumber
    }
    
    static var semanticVersionString: String {
        return "\(self.appVersionString).\(self.appBuildString)"
    }
    
    static var versionBuildString: String {
        let version = self.appVersionString, build = self.appBuildString
        return version == build ? "v\(version)" : "v\(version) (\(build))"
    }
    
    static var bundleIdentifier: String {
        return Bundle.main.bundleIdentifier ?? ""
    }
    
    static let isRunningUnitTests: Bool = {
        let env = ProcessInfo.processInfo.environment
        return env.keys.contains(where: { $0.starts(with: "XCTest") })
    }()
}
