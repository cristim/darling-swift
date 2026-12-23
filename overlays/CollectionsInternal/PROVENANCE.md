# Provenance of CollectionsInternal.framework

| | |
|---|---|
| Upstream | <https://github.com/apple/swift-collections> |
| Submodule | `src/external/swift-collections` of the main repository, the upstream repository itself |
| Tag | 1.4.0 (commit `8d9834a6189db730f6264db7556a7ffb751e99ee`), **provisional**: the release the original library was built from is not known. 1.3.0 and 1.4.0 are measured, see "Export names"; 1.5.1, 1.6.0 and 1.7.0 are untried |
| Licence | Apache-2.0 with the Runtime Library Exception (`LICENSE.txt` of the checkout) |
| Use | Ten module directories of `Sources` are compiled as one Swift module `CollectionsInternal` (the package's `COLLECTIONS_SINGLE_MODULE` switch) and linked as `/System/Library/PrivateFrameworks/CollectionsInternal.framework`. No upstream file is copied into this repository and none is rewritten |

Sources read for this overlay: the swift-collections repository and the exported symbol names (names only, no code) of
the library that the overlay replaces. No Apple binary was disassembled and no private source was read.

## What is compiled

`InternalCollectionsUtilities`, `BasicContainers`, `BitCollections`, `ContainersPreview`, `DequeModule`,
`HashTreeCollections`, `HeapModule`, `OrderedCollections`, `RopeModule`, `TrailingElementsModule`. Not compiled: the
`Collections` umbrella and `SortedCollections` (the original has no sorted types).

Compiler settings (from `Package.swift`): `-package-name swift-collections`, `-DCOLLECTIONS_SINGLE_MODULE`, the
`SwiftStdlib` availability macros, the experimental features `BuiltinModule`, `Lifetimes`, `InoutLifetimeDependence`,
`SuppressedAssociatedTypes`, `AddressableParameters` and `AddressableTypes`, and the upcoming feature
`MemberImportVisibility`. No library evolution. The traits (`UnstableContainersPreview`, `UnstableSortedCollections`,
`UnstableHashedContainers`) are off, as by default. No module outside the package is imported or linked.

## Export names

Against the 4265 names of the original library, without library evolution (CI run 51423098500 of cristim/darling):

| Tag | Missing | Extra |
|---|---|---|
| 1.3.0 | 8 | 13 |
| 1.4.0 | @@COLLECTIONS-1.4.0@@ |

The 8 names that 1.3.0 does not export:

- five of `_HeapSourceCompatibilityShim` (the protocol, its `Element` and the conformance of `Heap`), a type that
  neither 1.3.0 nor 1.4.0 has;
- the getter and property descriptor of `_UnsafeBitSet._Word.allBits`;
- `UnsafeMutableBufferPointer.initialize(fromContentsOf:)` generic over any `Collection`, which neither tag declares
  in that form.

The 13 extra ones of 1.3.0: eight `_UnsafeBitSet` operations on a `Range<UInt>`, the getters and property descriptors of
`BigString.Index._isKnownScalarAligned` and `_isKnownCharacterAligned`, and the load marker that
`add_darling_swift_library` gives every library.

## Rope and utilities symbols

`libswiftFoundation.dylib` links its own `_RopeModule` and `InternalCollectionsUtilities` (overlays/Collections) with
their symbols hidden. The original CollectionsInternal exports the Rope and BigString API under its own module name
(780 of its names), and so does this build, because the modules are one. No symbol has `_RopeModule` or
`InternalCollectionsUtilities` as its module, so the hidden Foundation copies and this framework do not collide.

## Checks

- `tests/swiftpkg-exports.py <CollectionsInternal binary> tests/collectionsinternal-exports.txt CollectionsInternal`:
  the export names are the listed ones. The list names as known only the six missing names whose declarations 1.4.0
  lacks (the shim and `initialize`); other differences of 1.4.0 are reported until they are measured and listed.
- `tests/collectionsInternal.swift`: behaviour of the collections (guest test).
