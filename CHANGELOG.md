# Changelog

## 4.0

4.0 removes API that no longer works on current iOS versions, fixes many bugs, and adds helpers that several apps had copied.

**Installation:** 4.0 is not on CocoaPods Trunk, because Trunk became read-only on 2 December 2026. Use Swift Package Manager, or point the pod at the git tag:

```ruby
pod 'FazeKit', :git => 'https://github.com/NextFaze/FazeKit.git', :tag => '4.0'
```

### Breaking changes

- **The minimum deployment target is iOS 15.** Xcode 27 cannot build for iOS 14.

- **Removed `ResourceUtils` image storage:** `documentPath`, `imagesPath`, `saveImage(_:filename:)`, `loadImage(filename:)` and `deleteImage(filename:)`. `imagesPath` ignored its `photos` folder and used the root of `Library/`.
- **Removed stale device and screen API:**
  - `UIDevice.is3_5Inch()` … `is6_5Inch()`, `isSmallPhone()`, `isTwitterAvailable()`, `isSocialAvailable()` and `isPirated()`.
  - `UIScreen.maxLength*`, `screenWidth`, `screenHeight`, `screenMaxLength` and `screenMinLength`. These values were cached once, so they were wrong after rotation.
  - `UIApplication.incrementNetworkActivityIndicator()` and `decrementNetworkActivityIndicator()`. iOS 13 removed the status bar indicator.
  - `UIImage.imageByScalingAndRotating(maxSize:)`. Use `resizedImage(newSize:quality:)`.
- **Email checks moved to `EmailValidator`:**
  - `EmailValidator.isValid(_:strict:)` replaces `ResourceUtils.isValidEmailAddress(_:stricterFilter:)`.
  - `EmailValidator.checkDomain(_:allowedDomains:)` returns `.valid`, `.typo(suggestion:)` or `.blocked`.
  - The old `ResourceUtils` functions still work, but they are deprecated.
- **Image filter generators with no natural size** take a `size` parameter. Examples are `constantColor`, `checkerboard` and `linearGradient`. The default is `Generators.defaultSize` (300 × 300). Before, these generators returned an image of infinite size.
- **`setConstraintsToSuperview`:**
  - `trailing` and `bottom` are insets, the same as `top` and `leading`. Before, a positive value moved the view outside its superview.
  - The function sets `translatesAutoresizingMaskIntoConstraints` to `false` and returns the constraints.
- **New helpers can conflict with app copies.** An app that has its own `asDictionary()`, `prettyPrintedJson`, `getVersionAndBuild()`, `allUnderlyingErrors`, `UIEdgeInsets(equal:)` or `NSMutableAttributedString(string:attributes:subStringPairs:)` can get "ambiguous use" errors. Delete the app copy to fix the error.

### Behavior changes

- `DateComponents` `<`, `>`, `<=` and `>=` were inverted. They now give the correct result, which is the opposite of the 3.x result.
- `OperatingSystemVersion` comparisons now compare the major, minor and patch numbers in order. Before, `13.9.0 > (14, 0, 0)` was `true`.
- `UIColor(source:)` and `UIColor(md5:)` now give the same color on every launch. The colors are different from 3.x.
- FazeKit's `[Any]` decoding now gives `Int` for whole numbers, the same as `[String: Any]` decoding. Before, it gave `Double`.
- `UIColor` integer components (`redInt`, `rgbaInt`, …) round to the nearest value and clamp to 0…255. Before, they truncated.
- Optional `Any` accessors read JSON booleans as `Bool`. Before, `boolValue` was `nil` and `intValue` was `1` for JSON `true`.

### Fixes

- **Image filters work on normal images.** Every `ImageFilters` function returned `nil` unless Core Image had created the image. The filters now apply the image orientation, and they return CGImage-backed images.
- Image filters and generators no longer crash with UIKit colors such as `.red`.
- `String.isMatch` and `getMatches` search the whole string when it contains emoji.
- `NSAttributedString.trimmingCharacters(in:)` no longer corrupts emoji.
- `String.substring(_:length:)` clamps the range. `indexOf(_:startIndex:)` returns `nil` when the start is out of range. Before, both crashed.
- `UIColor(hexString:)` reads 4-digit and 8-digit ARGB, so the output of `hexStringARGB` reads back.
- `Data.base64URLEncodedString(options:)` uses its `options`.
- `resizedImageWithContentMode` returns `nil` for an unsupported content mode instead of crashing. It now supports `.scaleToFill`.
- `UIImage.coloredImage` no longer leaves an image context open.
- **Email checks:**
  - The checks look only at the domain, so `j.coombs@gmail.com` is valid.
  - The checks ignore case and leading or trailing whitespace.
  - The strict pattern rejects double dots, dots at the ends of the local part, and hyphens at the ends of a domain label. It accepts an apostrophe, as in `o'brien@example.com`.
  - The lax pattern rejects whitespace and a second `@`.
  - `checkDomain` finds typos one edit away from popular domains, such as `gmajl.com`.
- Replaced deprecated APIs: `CC_MD5` with CryptoKit, `scanHexInt32` with `scanHexInt64`, and `UIGraphicsBeginImageContext` with `UIGraphicsImageRenderer`.

### New

- `NSMutableAttributedString(string:attributes:subStringPairs:)`. It skips a missing substring.
- `Encodable.prettyPrintedJson`, `toJSONData(encoder:)` and `asDictionary(encoder:)`. `Decodable.init(jsonObject:decoder:)`.
- `UIEdgeInsets` and `NSDirectionalEdgeInsets` `init(equal:)` and `init(horizontal:vertical:)`.
- `Bundle.shortVersionString`, `buildVersionString`, `buildNumber` and `getVersionAndBuild()`.
- `NSError.allUnderlyingErrors`.
- `String` `subscript(safe:)`.
- `setConstraintsToSuperview(toSafeArea:)`.
- `ResourceUtils.arrayFromFile(_:bundle:)` and `fileExistsInMainBundle(_:ofType:bundle:)`.

### Migration from 3.x

1. Replace `UIDevice` inch checks with size classes or with the window size.
2. Replace `ResourceUtils` email calls with `EmailValidator`. The old calls compile, but they show warnings.
3. Find `DateComponents` comparisons, and check each one. The result is now the opposite of the 3.x result.
4. Delete app copies of the new helpers if the compiler reports "ambiguous use".
