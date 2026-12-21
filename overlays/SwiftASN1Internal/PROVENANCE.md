# Provenance of SwiftASN1Internal.framework

| | |
|---|---|
| Upstream | <https://github.com/apple/swift-asn1> |
| Fork used as the submodule | <https://github.com/cristim/darling-swift-asn1> at `src/external/swift-asn1` |
| Tag | **TODO: 1.8.1 is provisional** (commit `298eca20ac3bff311aea140d21ee221f1cc04460`). The original library has the ASN1String family (`Basic ASN1 Types/ASN1Strings.swift`), which first appears in 1.8.0, so the release is 1.8.0 or 1.8.1; 1.8.0 is `ce3646c28fe4db327f058be564f51229adcaa9ef`. 1.4.0, 1.5.1 and 1.7.0 lack 37 names that 1.8.x should have |
| Licence | Apache-2.0 (`LICENSE.txt` of the checkout) |
| Use | `Sources/SwiftASN1` is compiled into the Swift module `SwiftASN1Internal` and linked as `/System/Library/PrivateFrameworks/SwiftASN1Internal.framework`. No upstream file is copied into this repository |

Sources read for this overlay: the swift-asn1 repository and the exported symbol names (names only, no code) of the
library that the overlay replaces. No Apple binary was disassembled and no private source was read.

## Changes to the upstream sources

- `rewrite-sources.cmake` copies the Swift files into the build directory with `@inlinable` (284 times) and
  `@usableFromInline` (40 times) removed, as the original library does not export or inline those bodies. The counts
  are checked; an `@frozen` stops the build (there is none in 1.8.1).
- `version.c` defines `SwiftASN1InternalVersionNumber` and `SwiftASN1InternalVersionString`, which the original
  library exports. Their values here come from the swift-asn1 release.
- Compiler settings: `-package-name swift-asn1` and the library evolution of `add_darling_swift_library`.

## Probe data needed

- The values of `SwiftASN1InternalVersionNumber` and `SwiftASN1InternalVersionString` in the original library (the
  names are known, the data is not).
- Whether 1.8.0 or 1.8.1 is the release: the compile step reports the missing and extra counts of both.
