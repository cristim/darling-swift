# Provenance of InternalSwiftProtobuf.framework

| | |
|---|---|
| Upstream | <https://github.com/apple/swift-protobuf> |
| Submodule | `src/external/swift-protobuf` of the main repository, the upstream repository itself |
| Tag | `1.33.3` (commit `c169a5744230951031770e27e475ff6eefe51f9d`), chosen by the measurement in "Choosing the tag" |
| Licence | Apache-2.0 with the Runtime Library Exception (`LICENSE.txt` of the checkout) |
| Use | `Sources/SwiftProtobuf` is compiled into the Swift module `InternalSwiftProtobuf` and linked as `/System/Library/PrivateFrameworks/InternalSwiftProtobuf.framework`. No upstream file is copied into this repository |

Sources read for this overlay: the swift-protobuf repository, the public SDK of the build, and the exported symbol
names (names only, no code) of the library that the overlay replaces. No Apple binary was disassembled and no private
source was read.

## Changes to the upstream sources

`rewrite-sources.cmake` copies `BinaryDelimited.swift` into the build directory with two changes; every other file is
compiled as it is in the checkout. Each change is counted and stops the build when the count differs.

1. `InputStream`/`OutputStream` become `NSInputStream`/`NSOutputStream` (11 names).
2. `stream.streamError` becomes `stream.streamError()` (3 reads): in the Darling Foundation it is a method.

Compiler settings: `-package-name swift-protobuf` and the upcoming feature `ExistentialAny` (from `Package.swift`), and
the library evolution of `add_darling_swift_library`.

## Choosing the tag

Measured against the export names of the original library, on evolution builds with the changes above
(missing / extra names):

| Tag | Missing | Extra |
|---|---|---|
| 1.44.0 | 40 | 88 |
| 1.40.0 | 40 | 75 |
| 1.37.0 | 40 | 16 |
| 1.35.1 | 0 | 14 |
| 1.33.3 | 0 | 5 |

1.33.3 has the fewest of both, so it is the pinned tag. From 1.37.0 on, 40 names of the original library are not
exported. CI run 51423098500 of cristim/darling measured 0 missing and 5 extra of 5160 names for 1.33.3: the load
marker that `add_darling_swift_library` gives every library, `AsyncMessageSequence`'s iterator's `nextVarInt` (two
symbols), and the `RawSpan` forms of `Message.init(serializedBytes:)` and `merge(serializedBytes:)`.

## Checks

- `tests/swiftpkg-exports.py <InternalSwiftProtobuf binary> tests/internalswiftprotobuf-exports.txt InternalSwiftProtobuf`:
  the export names are the listed ones, with the differences above marked as known.
- `tests/internalSwiftProtobuf.swift`: behaviour of the library (guest test).
