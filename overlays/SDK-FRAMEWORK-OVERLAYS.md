# Overlays for SDK frameworks

Built by `sdk-frameworks.cmake` (included from the parent CMakeLists.txt): IOKit, CoreAudio, Compression, CoreText, UniformTypeIdentifiers and CoreData (see README.md).

Sources: `apple/swift` tag `swift-5.2.2-RELEASE` (d66af16429153d81a8f5791a6da9d9b3d4b61bc7),
`stdlib/public/Darwin/<Framework>`, unmodified. Swift 5.3 and later removed these directories from apple/swift, so
5.2.2 is the last open-source version; `Dispatch`, `Foundation` and the other base overlays come from 5.4 as
described in README.md. Compression needs the SDK's `Compression` Clang module. AppKit needs the AppKit headers, module map and `AppKit.apinotes` of the main repository's cocotron (the Swift names of the nested types, typed enums and refined functions the overlay uses); its sources are the six files of `stdlib/public/Darwin/AppKit`, plus the additions of newer SDKs written for Darling from the public API documentation (`DiffableSnapshot.swift`, `ViewInvalidating.swift`, `Suggestions.swift`, `Application+HDR.swift`, `PopUpButton.swift`, `MenuItem+AppKit.swift`, `DiffableDataSources.swift`, `AppKitAttributes.swift`); `tests/appkit_*.swift` cover them.

The other Swift 5.2.2 overlays are still shipped as prebuilt binaries; their sources do not compile against
Darling's framework headers yet.

`CoreText` is not from apple/swift either: `CoreText/CoreText.swift` is written for Darling from the public API. It declares `AttributedString.AdaptiveImageGlyph` (image content, equality, hashing, Codable) and the package-access conversions to and from `CTAdaptiveImageGlyph` under the mangled names macOS exports from CoreText (checked with the SDK's CoreText.tbd: 18 of the 24 AdaptiveImageGlyph names are defined). `contentIdentifier` and `contentDescription` are always empty and `contentType` is `public.heic` (observed on macOS 26.1 with non-glyph data; the content format they read for a real glyph is not documented). Codable is a keyed container with the keys imageContent, contentIdentifier, contentDescription. The AppKit key `AdaptiveImageGlyphAttribute` is not provided (it needs `NSAdaptiveImageGlyph`). The class `CTAdaptiveImageGlyph` itself is CoreText's (darling-cocotron) and is declared for Swift by `CoreText/shims`. `tests/coretext_adaptive_image_glyph.swift` covers it. macOS exports these symbols from CoreText itself, so a CoreText that does not re-export or contain this library does not make them reachable through its install name.

`UniformTypeIdentifiers` is not from apple/swift: `UniformTypeIdentifiers/UniformTypeIdentifiers.swift` is written for Darling from the framework's documented Swift API (UTType, UTTagClass). UTType wraps Darling's Objective-C UTType, which the framework's Clang module and `UniformTypeIdentifiers.apinotes` in the SDK import as `UTTypeReference`. `UTHardwareColor` is opaque (one case, `unknown`; Apple's cases are not public) and exists because CoreDevice binds its metadata, `hashValue` and conformances; `URL.appendingPathComponent(_:conformingTo:)` is included. The other URL extensions, String and NSItemProvider extensions, `referenceAccessoryURL`, `setDefaultHandler(to:completionHandler:)` and the static types whose Objective-C constants Darling does not export yet are not included. `tests/uniform_type_identifiers.swift` and `tests/uti_hardware_color.swift` cover it. The underscore members CoreDevice also binds (`UTType._deviceModelCode(enclosureColor:)`, `_mac`, `_iPad`, `_iPhone`, `_iPodTouch`, `_appleTV`, `_appleWatch`, `_appleVisionPro`, `_homePod`) are not public API and are not implemented.

Network (`overlays/Network`, 12 files) is the same tag's `stdlib/public/Darwin/Network`, unmodified. It also imports
the shim module `_SwiftNetworkOverlayShims` (`overlays/shims/NetworkOverlayShims.h`, see DARLING-CHANGES.md), and it needs
libnetwork's prototypes for the `nw_*` functions and the Network and Security Clang module maps in the SDK. The C side
is still largely stubs in libnetwork, so the Swift types construct and compile but most operations do nothing yet.

## CoreMedia

The source overlay uses the Apache-2.0 Swift Runtime Library Exception sources from
[Swift 5.0 CoreMedia](https://github.com/swiftlang/swift/tree/swift-5.0-RELEASE/stdlib/public/SDK/CoreMedia).
The imported call labels and Boolean conversions match Darling's CoreMedia headers.
`CMTimebase.swift` is written for Darling from the public API and the SDK module interface: the `_CMInitTrampoline` and
`_CMTimebaseInitTrampoline` protocols and the `CMTimebase` initializers (`sourceClock:`, `sourceTimebase:` and the
deprecated `master` spellings) over `CMTimebaseCreateWithSourceClock` and `CMTimebaseCreateWithSourceTimebase`.
The prebuilt library remains the fallback for installations built without Swift.

## Contacts

`CNError.affectedRecords`, `affectedRecordIdentifiers` and `keyPaths`, unmodified.
Sources: `stdlib/public/Darwin/Contacts` at the tag above (Apache License 2.0 with Runtime Library Exception), headers kept. Built only when the main repository lists
`Contacts` in `DARLING_SWIFT_SDK_OVERLAYS`. `tests/contacts.swift` and `tests/contacts.exports` cover it.

## CoreLocation

`CLLocationCoordinate2D` bridging to `NSValue`. `CLError.swift` is unmodified and has no macOS declarations.
Sources: `stdlib/public/Darwin/CoreLocation` at the tag above (Apache License 2.0 with Runtime Library Exception), headers kept. Built only when the main repository lists
`CoreLocation` in `DARLING_SWIFT_SDK_OVERLAYS`. `NSValue.swift` is `NSValue.swift.gyb` expanded with `utils/gyb.py --line-directive ''` of the same tag. One edit: the
source calls `NSValue.method(for:)` for `valueWithMKCoordinate:` and takes a nil result to mean that MapKit is not
loaded. Darling's headers import the method as non-optional, and objc4 returns the forwarding IMP, not nil, for a
missing method, so the overlay asks `NSValue.responds(to:)` first. `tests/corelocation.swift` bridges a coordinate
without MapKit, or with it loaded first when given the argument `mapkit`; `tests/corelocation.exports` lists the exports.

## CryptoTokenKit

The `TKSmartCard` `send(ins:...)` and `withSession` wrappers, unmodified.
Sources: `stdlib/public/Darwin/CryptoTokenKit` at the tag above (Apache License 2.0 with Runtime Library Exception), headers kept. Built only when the main repository lists
`CryptoTokenKit` in `DARLING_SWIFT_SDK_OVERLAYS`. The test calls no card: it looks the mangled names up with `dlsym`, since calls bind lazily. `tests/cryptotokenkit.exports` lists the exports.

## OpenCL

`clSetKernelArgsListAPPLE`, unmodified.
Sources: `stdlib/public/Darwin/OpenCL` at the tag above (Apache License 2.0 with Runtime Library Exception), headers kept. Built only when the main repository lists
`OpenCL` in `DARLING_SWIFT_SDK_OVERLAYS`. The test passes an empty argument list, which needs no device. `tests/opencl.exports` lists the exports.

## CloudKit

`CloudKit` is the 13 `.swift` files of `stdlib/public/Darwin/CloudKit` at the tag above (Apache License 2.0 with Runtime
Library Exception; the file headers are kept). It is built only when the main repository lists `CloudKit` in
`DARLING_SWIFT_SDK_OVERLAYS` and the CoreLocation overlay is a target; without the latter the configuration warns and
keeps the prebuilt. It compiles against Darling's CloudKit headers, which declare the C types under the names 5.2.2
uses (`CKShare_Participant_Role` and the others, by `NS_SWIFT_NAME`), so none needs renaming. The edits, each marked
`Darling:` in the source, are all inside bodies and leave the exported names as the declarations give them:

| File | Edit | Reason |
|---|---|---|
| `CKRecordValue.swift`, `fromObjcRecordValue` of `Int`, `UInt`, `Int8`, `UInt8`, `Int16`, `UInt16`, `Int32`, `UInt32`, `Int64`, `UInt64` | `intValue`, `uintValue`, `int8Value`, ... `uint64Value` become `integerValue`, `unsignedIntegerValue`, `charValue`, `unsignedCharValue`, `shortValue`, `unsignedShortValue`, `intValue`, `unsignedIntValue`, `longLongValue`, `unsignedLongLongValue` | Darling's Foundation does not give `NSNumber` the sized Swift accessors, and its `intValue` is `Int32` |
| `CKRecordValue.swift`, `NSNumber.swiftNativeValue()` | `int64Value` becomes `longLongValue` | the same |
| `CKRecordValue.swift`, `Array.objcRecordValue()` | `NSMutableArray()` is force unwrapped | Darling's `init` imports as optional |
| `TypealiasStrings.swift`, the getters of `modifySubscriptionsCompletionBlock` and `fetchSubscriptionCompletionBlock` | the stored block is wrapped in one that converts the error to `NSError?` | Darling's headers declare these blocks with a parameter that imports as `NSError?`, not `Error?` |

A getter of one of the two completion blocks therefore returns a new closure each time.
`tests/cloudkit.swift` covers record values of every number type, the `CKError` accessors, identifiers and the two
blocks, without a server or an account. `tests/cloudkit.exports` lists the exports for `tests/exact_exports.py`.

## AVFoundation

`AVFoundation/` is `stdlib/public/Darwin/AVFoundation` of `swift-5.2.2-RELEASE` (d66af16429153d81a8f5791a6da9d9b3d4b61bc7),
Apache License v2.0 with Runtime Library Exception, with two adaptations:

- `AVCaptureVideoDataOutput.swift`: `availableVideoPixelFormatTypes` reads `unsignedIntValue` for `uint32Value`,
  which Darling's NSNumber API notes do not provide. The same spelling in the iOS-only branches of
  `AVCapturePhotoOutput.swift` is not compiled and is left as upstream has it.
- `NSValue.swift` is `NSValue.swift.gyb` expanded with that tag's `utils/gyb.py`.

It is built only when the main repository lists `AVFoundation` in `DARLING_SWIFT_SDK_OVERLAYS`, because it needs
declarations of that repository's AVFoundation: the `NSValue` CMTime, CMTimeRange and CMTimeMapping members with
their Swift names, `availableVideoCVPixelFormatTypes`, `AVError` as an `NS_ERROR_ENUM`, and `AVMediaType` and
`AVFileType` as `NS_EXTENSIBLE_STRING_ENUM`. Without the last, `AVError.fileType` still compiles but has another mangled name.
The prebuilt-install rule of darling-swift#231 is also required; without it the x86_64 prebuilt is installed over the
built library.
Of the `AVError.Code` values only `unknown` is declared so far, the one that Darling's headers give a number.

`tests/avfoundation.swift` covers the accessors and the NSValue bridging. `tests/exact_exports.py
tests/avfoundation.exports <dylib>` checks that the linked library exports exactly the listed names.

## SpriteKit

`SKColor`, the `SKWarpGeometryGrid` initializer and replacing methods, and the playground quick looks, unmodified.
`SpriteKitQuickLooks.swift` is the `.gyb` source expanded with `utils/gyb.py --line-directive ''` of the same tag. It needs
the module map, the AppKit import and the warp grid of the main repository's SpriteKit. Darling's SpriteKit has no
`_copyImageData`, so each quick look is an empty image.
Sources: `stdlib/public/Darwin/SpriteKit` at the tag above (Apache License 2.0 with Runtime Library Exception). Built only when the main repository lists
`SpriteKit` in `DARLING_SWIFT_SDK_OVERLAYS`. `tests/spritekit.swift` and `tests/spritekit.exports` cover it.

## MapKit

`MKCoordinateSpan` bridging to `NSValue`. `NSValue.swift` is the `.gyb` source expanded with
`utils/gyb.py --line-directive ''` of the same tag. It needs the CoreLocation overlay and the main repository's MapKit
headers that import the other frameworks' delegate protocols.
Sources: `stdlib/public/Darwin/MapKit` at the tag above (Apache License 2.0 with Runtime Library Exception). Built only when the main repository lists
`MapKit` in `DARLING_SWIFT_SDK_OVERLAYS`. `tests/mapkit.swift` and `tests/mapkit.exports` cover it.

## Photos

The `PHProjectChangeRequest.removeAssets` overloads, unmodified. `PHChange.swift` has no macOS declarations.
Sources: `stdlib/public/Darwin/Photos` at the tag above (Apache License 2.0 with Runtime Library Exception), headers kept. Built only when the main repository lists
`Photos` in `DARLING_SWIFT_SDK_OVERLAYS`. The test calls nothing: it looks the mangled names up with `dlsym`, since calls bind lazily. `tests/photos.exports` lists the exports. A program that imports both Photos and Foundation does not compile until
Darling's `Photos/NSProgressReporting.h` stops redeclaring Foundation's protocol, so the test does not compile yet.

## Vision

`VNFaceLandmarkRegion2D.normalizedPoints` and `pointsInImage(imageSize:)`, unmodified.
Sources: `stdlib/public/Darwin/Vision` at the tag above (Apache License 2.0 with Runtime Library Exception), headers kept. Built only when the main repository lists
`Vision` in `DARLING_SWIFT_SDK_OVERLAYS`. The test calls nothing: it looks the mangled names up with `dlsym`, since calls bind lazily. `tests/vision.exports` lists the exports.

## GLKit

Element subscripts of the GLKit vector, matrix and quaternion types.
Sources: `stdlib/public/Darwin/GLKit` at the tag above (Apache License 2.0 with Runtime Library Exception), headers kept. Built only when the main repository lists
`GLKit` in `DARLING_SWIFT_SDK_OVERLAYS`. `GLKMath.swift` is `GLKMath.swift.gyb` expanded with
`utils/gyb.py --line-directive ''` of the same tag and not edited. `tests/glkit.swift` reads every element of every
type; `tests/glkit.exports` lists the exports.

## MetalKit

`MTKMesh.newMeshes(asset:device:)` and the vertex descriptor conversions that throw. One change from the 5.2.2 source:
`MTKModelIOVertexDescriptorFromMetalWithError` returns `result!`, because Darling's header does not mark that result
nonnull (the function returns nil with an error, which is thrown first). It needs the ModelIO and MetalKit module maps of
the main repository and darling-metal's `NS_REFINED_FOR_SWIFT`; no Metal or ModelIO overlay.
Sources: `stdlib/public/Darwin/MetalKit` at the tag above (Apache License 2.0 with Runtime Library Exception). Built only
when the main repository lists `MetalKit` in `DARLING_SWIFT_SDK_OVERLAYS`. `tests/metalkit.swift` and
`tests/metalkit.exports` cover it.

## SafariServices

`SFSafariServicesAvailable(_:)`, unmodified, with `SafariServicesOverlayShims.h` in `shims/`.
Sources: `stdlib/public/Darwin/SafariServices` and `stdlib/public/SwiftShims` at the tag above (Apache License 2.0 with Runtime Library Exception), headers kept. Built only when the main repository lists
`SafariServices` in `DARLING_SWIFT_SDK_OVERLAYS`; it needs `SafariServices/SFSwiftOverlaySupport.h` from that repository.
The function reads `_SFSafariServicesAvailable` and `_SFSafariServicesVersion`, which Darling does not define: it has no
Safari. Both stay weak imports resolved by flat lookup (`ld -U`), so their addresses are null and the function answers
false for every version. `tests/safariservices.swift` checks that and `tests/safariservices.exports` lists the exports.
