# Provenance of InternalSwiftProtobuf.framework

| | |
|---|---|
| Upstream | <https://github.com/apple/swift-protobuf> |
| Fork used as the submodule | <https://github.com/cristim/darling-swift-protobuf> at `src/external/swift-protobuf` |
| Tag | **TODO: 1.35.1 is provisional** (commit `5596511fce902e649c403cd4d6d5da1254f142b7`). The release the original library was built from is not known; see "Choosing the tag" |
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

Compiler settings (from `Package.swift`): `-package-name swift-protobuf`, `-enable-experimental-feature
ExistentialAny`, `-DBinaryDelimitedStreams`, and the library evolution of `add_darling_swift_library`.

## Choosing the tag

Measured against the export names of the original library (`exports/`), on evolution builds with the changes above
made by hand: 1.44.0 builds with the rewrites; before them it had 43 names missing and 88 extra. The counts of the
rewritten build, and of 1.33.3, 1.35.1, 1.37.0 and 1.40.0, were not measured yet. Pick the tag with the fewest missing
names (`overlays/tests/internal-swift-exports.py`), then replace the TODO above and the gitlink.
