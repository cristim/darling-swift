// SPDX-License-Identifier: Apache-2.0
// Copyright (C) 2026 Darling Developers
//
// Clean-room Spatial Swift overlay for Darling, written strictly from Apple's
// public Spatial documentation (https://developer.apple.com/documentation/spatial)
// and standard 3D/quaternion math.

@_exported import Spatial
@_exported import simd

public typealias Angle2D = SPAngle
public typealias Point3D = SPPoint3D
public typealias Vector3D = SPVector3D
public typealias Size3D = SPSize3D
public typealias RotationAxis3D = SPRotationAxis3D
public typealias Rotation3D = SPRotation3D
public typealias EulerAngles = SPEulerAngles
public typealias Pose3D = SPPose3D
public typealias AffineTransform3D = SPAffineTransform3D
public typealias ProjectiveTransform3D = SPProjectiveTransform3D

extension SPAngle {
  public init(degrees: Double) {
    self = SPAngleMakeWithDegrees(degrees)
  }

  public var degrees: Double {
    get { SPAngleGetDegrees(self) }
    set { self = SPAngleMakeWithDegrees(newValue) }
  }

  public static let zero = SPAngle(radians: 0.0)

  public static func radians(_ value: Double) -> SPAngle {
    SPAngleMakeWithRadians(value)
  }

  public static func degrees(_ value: Double) -> SPAngle {
    SPAngleMakeWithDegrees(value)
  }
}

extension SPPoint3D {
  public init(x: Double = 0.0, y: Double = 0.0, z: Double = 0.0) {
    self = SPPoint3DMake(x, y, z)
  }

  public var x: Double {
    get { vector.x }
    set { vector.x = newValue }
  }

  public var y: Double {
    get { vector.y }
    set { vector.y = newValue }
  }

  public var z: Double {
    get { vector.z }
    set { vector.z = newValue }
  }

  public static let zero = SPPoint3D()
}

extension SPVector3D {
  public init(x: Double = 0.0, y: Double = 0.0, z: Double = 0.0) {
    self = SPVector3DMake(x, y, z)
  }

  public var x: Double {
    get { vector.x }
    set { vector.x = newValue }
  }

  public var y: Double {
    get { vector.y }
    set { vector.y = newValue }
  }

  public var z: Double {
    get { vector.z }
    set { vector.z = newValue }
  }

  public static let zero = SPVector3D()
}

extension SPSize3D {
  public init(width: Double = 0.0, height: Double = 0.0, depth: Double = 0.0) {
    self = SPSize3DMake(width, height, depth)
  }

  public var width: Double {
    get { vector.x }
    set { vector.x = newValue }
  }

  public var height: Double {
    get { vector.y }
    set { vector.y = newValue }
  }

  public var depth: Double {
    get { vector.z }
    set { vector.z = newValue }
  }

  public static let zero = SPSize3D()
}

extension SPRotationAxis3D {
  public init(x: Double = 0.0, y: Double = 0.0, z: Double = 0.0) {
    self = SPRotationAxis3DMake(x, y, z)
  }

  public var x: Double {
    get { vector.x }
    set { vector.x = newValue }
  }

  public var y: Double {
    get { vector.y }
    set { vector.y = newValue }
  }

  public var z: Double {
    get { vector.z }
    set { vector.z = newValue }
  }

  public static let x = SPRotationAxis3D(x: 1.0, y: 0.0, z: 0.0)
  public static let y = SPRotationAxis3D(x: 0.0, y: 1.0, z: 0.0)
  public static let z = SPRotationAxis3D(x: 0.0, y: 0.0, z: 1.0)
}

extension SPEulerAngleOrder {
  public static var xyz: SPEulerAngleOrder { SPEulerXYZ }
  public static var zxy: SPEulerAngleOrder { SPEulerZXY }

  @available(*, deprecated, renamed: "xyz")
  public static var pitchYawRoll: SPEulerAngleOrder { SPEulerPitchYawRoll }
}

extension SPEulerAngles {
  public typealias Order = SPEulerAngleOrder
}

extension SPRotation3D {
  public static let identity = SPRotation3DIdentity

  public init() {
    self = SPRotation3DIdentity
  }

  // Exports _$sSo12SPRotation3Da7SpatialEyABSo10simd_quatdacfC.
  public init(_ quaternion: simd_quatd) {
    self = SPRotation3DMakeWithQuaternion(quaternion)
  }

  @available(*, deprecated, renamed: "init(_:)")
  public init(quaternion: simd_quatd) {
    self = SPRotation3DMakeWithQuaternion(quaternion)
  }

  public init(angle: SPAngle, axis: SPRotationAxis3D) {
    self = SPRotation3DMakeWithAngleAxis(angle, axis)
  }

  public init(eulerAngles: SPEulerAngles) {
    self = SPRotation3DMakeWithEulerAngles(eulerAngles)
  }

  public var quaternion: simd_quatd {
    get { SPRotation3DGetQuaternion(self) }
    set { self = SPRotation3DMakeWithQuaternion(newValue) }
  }

  public var angle: SPAngle {
    get { SPRotation3DGetAngle(self) }
    // On .identity, axis is (0, 0, 0) so no rotation axis is defined; updating angle alone stays .identity.
    set { self = SPRotation3DMakeWithAngleAxis(newValue, axis) }
  }

  public var axis: SPRotationAxis3D {
    get { SPRotation3DGetAxis(self) }
    // On .identity, angle is 0 so updating axis alone stays .identity.
    set { self = SPRotation3DMakeWithAngleAxis(angle, newValue) }
  }

  public func eulerAngles(order: SPEulerAngleOrder) -> SPEulerAngles {
    SPRotation3DGetEulerAngles(self, order)
  }
}
