// SPDX-License-Identifier: Apache-2.0
// Copyright (C) 2026 Darling Developers
//
// Swift overlay test for Darling's clean-room Spatial module.

import Spatial
import simd

func check(_ condition: Bool, _ message: String) {
  if !condition {
    fatalError("FAIL: \(message)")
  }
}

func near(_ a: Double, _ b: Double, _ eps: Double = 1e-9) -> Bool {
  abs(a - b) <= eps
}

let q = simd_quatd(angle: .pi / 2.0, axis: simd_double3(0.0, 1.0, 0.0))
let r = SPRotation3D(q)
check(near(r.quaternion.vector.x, q.vector.x), "quaternion.x")
check(near(r.quaternion.vector.y, q.vector.y), "quaternion.y")
check(near(r.quaternion.vector.z, q.vector.z), "quaternion.z")
check(near(r.quaternion.vector.w, q.vector.w), "quaternion.w")
check(near(r.angle.degrees, 90.0), "angle degrees")
check(near(r.axis.x, 0.0) && near(r.axis.y, 1.0) && near(r.axis.z, 0.0), "axis y")

let rAlias = Rotation3D(q)
check(near(rAlias.angle.radians, .pi / 2.0), "Rotation3D alias")

check(SPEulerAngleOrder.xyz == SPEulerXYZ, "SPEulerAngleOrder.xyz")
check(SPEulerAngleOrder.zxy == SPEulerZXY, "SPEulerAngleOrder.zxy")
check(EulerAngles.Order.xyz == SPEulerXYZ, "EulerAngles.Order.xyz")
check(EulerAngles.Order.zxy == SPEulerZXY, "EulerAngles.Order.zxy")

let eIn = EulerAngles(angles: simd_double3(0.3, -0.4, 0.7), order: .xyz)
let rEuler = Rotation3D(eulerAngles: eIn)
let eOut = rEuler.eulerAngles(order: .xyz)
check(eOut.order == .xyz, "euler xyz order preserved")
let rEuler2 = Rotation3D(eulerAngles: eOut)
check(near(abs(simd_dot(rEuler.quaternion.vector, rEuler2.quaternion.vector)), 1.0), "euler xyz roundtrip")

let eZxyIn = EulerAngles(angles: simd_double3(0.3, -0.4, 0.7), order: .zxy)
let rZxy = Rotation3D(eulerAngles: eZxyIn)
let eZxyOut = rZxy.eulerAngles(order: .zxy)
check(eZxyOut.order == .zxy, "euler zxy order preserved")
let rZxy2 = Rotation3D(eulerAngles: eZxyOut)
check(near(abs(simd_dot(rZxy.quaternion.vector, rZxy2.quaternion.vector)), 1.0), "euler zxy roundtrip")
check(abs(simd_dot(rEuler.quaternion.vector, rZxy.quaternion.vector)) < 0.999, "xyz and zxy differ")

let p = Point3D(x: 1.0, y: 2.0, z: 3.0)
let v = Vector3D(x: 4.0, y: 5.0, z: 6.0)
let s = Size3D(width: 7.0, height: 8.0, depth: 9.0)
check(p.x == 1.0 && p.y == 2.0 && p.z == 3.0, "Point3D")
check(v.x == 4.0 && v.y == 5.0 && v.z == 6.0, "Vector3D")
check(s.width == 7.0 && s.height == 8.0 && s.depth == 9.0, "Size3D")

print("PASS: spatial_overlay")
