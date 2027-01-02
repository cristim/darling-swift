# Spatial Swift Overlay (Clean-Room)

Minimal clean-room implementation of `/usr/lib/swift/libswiftSpatial.dylib` for Darling, written strictly from Apple's public Spatial documentation (`https://developer.apple.com/documentation/spatial`) and standard 3D/quaternion math.

## Motivation

`RealityFoundation.framework` strongly links `/usr/lib/swift/libswiftSpatial.dylib` and binds `_$sSo12SPRotation3Da7SpatialEyABSo10simd_quatdacfC` (`SPRotation3D.init(_ quaternion: simd_quatd)`). Darling's `src/libSpatial/` (`src/libSpatial/CMakeLists.txt`, `src/libSpatial/libSpatial.c`) builds an intentionally empty `/usr/lib/libSpatial.dylib` and ships no Spatial framework headers or Swift overlay.

## Files

- `shims/DarlingSpatialShims.h`: C types (`SPAngle`, `SPPoint3D`, `SPVector3D`, `SPSize3D`, `SPRotationAxis3D`, `SPRotation3D`, `SPEulerAngleOrder`, `SPEulerAngles`, `SPPose3D`, `SPAffineTransform3D`, `SPProjectiveTransform3D`) and inline quaternion/axis-angle/Euler math helpers over Darling's `<simd/simd.h>`.
- `shims/module.modulemap`: build-time-only Clang module `Spatial` wrapping `DarlingSpatialShims.h`. Like `overlays/CoreMIDI/shims/module.modulemap`, this module map is passed via `-Xcc -fmodule-map-file=...` when building `libswiftSpatial.dylib` and is not installed into the SDK for downstream importers.
- `Spatial.swift`: Swift overlay extensions and public typealiases (`Rotation3D`, `Point3D`, `Vector3D`, `Size3D`, `Angle2D`, `RotationAxis3D`, `EulerAngles`, `Pose3D`, `AffineTransform3D`, `ProjectiveTransform3D`), including `SPRotation3D.init(_ quaternion: simd_quatd)`.
- `../tests/spatial_c_math.c`: standalone host-runnable C test for ABI layout, rotation math, and edge cases.
- `../tests/spatial_overlay.swift`: Swift overlay test covering `SPRotation3D(_:)`, `.quaternion`, `.angle`, `.axis`, and `.eulerAngles(order:)`.

## Open ABI Questions

1. `SPEulerAngleOrder` numeric raw values are not listed in the public documentation. `SPEulerXYZ = 1`, `SPEulerZXY = 2`, `SPEulerPitchYawRoll = SPEulerXYZ` are Darling-local placeholders and must be verified before relying on cross-SDK binary calls taking `SPEulerAngleOrder`. Unknown values return all-`NaN` Euler angles or rotations rather than falling back to `XYZ`.
2. `SPRotation3D` is modeled as `typedef struct { simd_double4 vector; } SPRotation3D;` (size 32, align 16, matching Darling's `simd_quatd`). This gives the exact mangled symbol `_$sSo12SPRotation3Da7SpatialEyABSo10simd_quatdacfC` when imported from Clang module `Spatial`.
3. `SPPoint3D`, `SPVector3D`, `SPSize3D`, and `SPRotationAxis3D` wrap `simd_double3` directly for uniform vector-register ABI across C and Swift; C callers access `.vector` (Swift adds `.x`/`.y`/`.z` and `.width`/`.height`/`.depth`).
4. `shims/module.modulemap` is not installed into Darling's SDK, so downstream Swift source code importing `Spatial` will still need SDK-installed Spatial headers/module map (or a dedicated `Spatial` framework module) if source compilation against `Spatial` is needed later.
5. Setting `SPRotation3D.angle` on `.identity` is a no-op because `.identity` has axis `(0, 0, 0)` and no defined rotation axis; callers wanting a rotation from `.identity` should use `init(angle:axis:)` or set `.quaternion`.
6. This overlay covers the core rotation conversions and geometry value types. Higher-level operations (`SPPose3D` composition, `SPAffineTransform3D`/`SPProjectiveTransform3D` decomposition, look-at, slerp, single-precision `*Float` types, `Codable`/`Equatable`/`Hashable` conformances) are intentionally left out until demanded.
