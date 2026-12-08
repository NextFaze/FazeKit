// swift-tools-version:5.5

import PackageDescription

let package = Package(
    name: "FazeKit",
    platforms: [
        .iOS(.v15),
    ],
    products: [
        .library(
            name: "FazeKit",
            targets: ["FazeKit"]),
    ],
    targets: [
        .target(
            name: "FazeKit"),
        .testTarget(
            name: "FazeKitTests",
            dependencies: ["FazeKit"]),
    ]
)
