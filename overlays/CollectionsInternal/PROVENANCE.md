# Provenance of CollectionsInternal.framework

| | |
|---|---|
| Upstream | <https://github.com/apple/swift-collections> |
| Fork used as the submodule | <https://github.com/cristim/darling-swift-collections> at `src/external/swift-collections` |
| Tag | 1.3.0 (commit `7b847a3b7008b2dc2f47ca3110d8c782fb2e5c7e`), **provisional**: the release the original library was built from is not known. It is the only tag measured: 26 names missing and 49 extra against the original's export names. 1.4.0, 1.5.1, 1.6.0 and 1.7.0 are in the fork and untried |
| Licence | Apache-2.0 with the Runtime Library Exception (`LICENSE.txt` of the checkout) |
| Use | Ten module directories of `Sources` are compiled as one Swift module `CollectionsInternal` (the package's `COLLECTIONS_SINGLE_MODULE` switch) and linked as `/System/Library/PrivateFrameworks/CollectionsInternal.framework`. No upstream file is copied into this repository and none is rewritten |

Sources read for this overlay: the swift-collections repository and the exported symbol names (names only, no code) of
the library that the overlay replaces. No Apple binary was disassembled and no private source was read.

## What is compiled

`InternalCollectionsUtilities`, `BasicContainers`, `BitCollections`, `ContainersPreview`, `DequeModule`,
`HashTreeCollections`, `HeapModule`, `OrderedCollections`, `RopeModule`, `TrailingElementsModule`. Not compiled: the
`Collections` umbrella and `SortedCollections` (the original has no sorted types).

Compiler settings (from `Package.swift`): `-package-name swift-collections`, `-DCOLLECTIONS_SINGLE_MODULE`, the traits
`UnstableContainersPreview` and `UnstableHashedContainers` as defines, the `SwiftStdlib` availability macros, the
experimental features `BuiltinModule`, `Lifetimes`, `InoutLifetimeDependence`, `SuppressedAssociatedTypes`, the upcoming
feature `MemberImportVisibility`, and `AddressableParameters`/`AddressableTypes` (commented out upstream, in the
measured configuration; the compile step checks whether they can go).

## Rope and utilities symbols

`libswiftFoundation.dylib` links its own `_RopeModule` and `InternalCollectionsUtilities` (overlays/Collections) with
their symbols hidden. The original CollectionsInternal exports the Rope and BigString API under its own module name
(780 of its names), and so does this build, because the modules are one. No symbol has `_RopeModule` or
`InternalCollectionsUtilities` as its module, so the hidden Foundation copies and this framework do not collide;
`overlays/tests/internal-swift-exports.py` asserts that.

## Probe data needed

None known. The release (1.3.0 against a later tag) is decided by the missing/extra counts of the compile step.
