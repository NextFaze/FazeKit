# FazeKit

[![Version](https://img.shields.io/github/v/tag/NextFaze/FazeKit?label=version&style=flat)](https://github.com/NextFaze/FazeKit/tags)
[![License](https://img.shields.io/cocoapods/l/FazeKit.svg?style=flat)](http://cocoapods.org/pods/FazeKit)
[![Platform](https://img.shields.io/cocoapods/p/FazeKit.svg?style=flat)](http://cocoapods.org/pods/FazeKit)
[![Swift Version](https://img.shields.io/badge/Swift-5.5-F16D39.svg?style=flat)](https://developer.apple.com/swift)

<img src="icon_rounded_512.png" width="180">

A collection of extensions and convenience functions on Foundation, UIKit and other Cocoa Frameworks, built in Swift for iOS development. The spiritual successor to [NFAllocInit](https://github.com/NextFaze/NFAllocInit).

Included are little things, like shorthand mutation of views:

```swift
view.left = 40.0
```

device accessors:

```swift
UIDevice.isPad()
```

and operator overloads for `Date`:

```swift
if oneDate < anotherDate {
    print("one date is earlier")
}
```

## Example

To run the example project, clone the repo, and run `pod install` from the Example directory first.

## Requirements

iOS 15.0

## Installation

### Swift Package Manager

Add FazeKit to your project via Xcode:

1. File > Add Package Dependencies...
2. Enter the repository URL: `https://github.com/NextFaze/FazeKit.git`

Or add it to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/NextFaze/FazeKit.git", from: "4.0.0")
]
```

### CocoaPods

CocoaPods Trunk became read-only on 2 December 2026, so FazeKit 4.0 and later are not on Trunk. `pod "FazeKit"` installs 3.0.4.

To use 4.0 with CocoaPods, point the pod at the git tag:

```ruby
pod 'FazeKit', :git => 'https://github.com/NextFaze/FazeKit.git', :tag => '4.0'
```

Swift Package Manager is the recommended way to install FazeKit.

## License

FazeKit is available under the APACHE 2.0 license. See the LICENSE file for more info.
