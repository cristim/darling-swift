// SPDX-License-Identifier: Apache-2.0
// Copyright (C) 2026 Darling Developers
//
// Clean-room C types and inline math helpers for Darling's Spatial Swift overlay,
// written strictly from Apple's public Spatial documentation
// (https://developer.apple.com/documentation/spatial) and standard 3D/quaternion math.

#ifndef DARLING_SPATIAL_SHIMS_H
#define DARLING_SPATIAL_SHIMS_H

#include <math.h>
#include <simd/simd.h>
#include <stdbool.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct {
    double radians;
} SPAngle;

typedef struct {
    simd_double3 vector;
} SPPoint3D;

typedef struct {
    simd_double3 vector;
} SPVector3D;

typedef struct {
    simd_double3 vector;
} SPSize3D;

typedef struct {
    simd_double3 vector;
} SPRotationAxis3D;

typedef struct {
    simd_double4 vector;
} SPRotation3D;

// NOTE: Public Apple documentation names SPEulerXYZ, SPEulerZXY, and deprecated
// SPEulerPitchYawRoll, but does not specify their numeric raw values. These
// values are Darling-local placeholders until verified against a public spec or
// dynamic API-boundary observation.
//
// Use fixed-width enum syntax where standard (ObjC/Swift Clang importer, C++11+,
// C23+), and fall back to typedef uint32_t + anonymous enum in strict C11 so
// headers stay warning-free under -Wpedantic while preserving the 32-bit ABI.
// Keep the enum tagless so Swift's ClangImporter mangles it as the typedef
// alias So17SPEulerAngleOrdera rather than So17SPEulerAngleOrderV.
#if defined(__OBJC__) || defined(__cplusplus) || (defined(__STDC_VERSION__) && __STDC_VERSION__ >= 202311L)
typedef enum : uint32_t {
    SPEulerXYZ = 1,
    SPEulerZXY = 2,
    SPEulerPitchYawRoll = SPEulerXYZ,
} SPEulerAngleOrder;
#else
typedef uint32_t SPEulerAngleOrder;
enum {
    SPEulerXYZ = 1,
    SPEulerZXY = 2,
    SPEulerPitchYawRoll = SPEulerXYZ,
};
#endif

typedef struct {
    simd_double3 angles;
    SPEulerAngleOrder order;
} SPEulerAngles;

typedef struct {
    SPPoint3D position;
    SPRotation3D rotation;
} SPPose3D;

typedef struct {
    simd_double4x3 matrix;
} SPAffineTransform3D;

typedef struct {
    simd_double4x4 matrix;
} SPProjectiveTransform3D;

static const SPRotation3D SPRotation3DIdentity = { { 0.0, 0.0, 0.0, 1.0 } };

static const double sp_pi = 3.14159265358979323846;

static inline double sp_clamp(double value, double lo, double hi) {
    if (value < lo)
        return lo;
    if (value > hi)
        return hi;
    return value;
}

static inline simd_double3 sp_make_double3(double x, double y, double z) {
    simd_double3 v = { x, y, z };
    return v;
}

static inline simd_double4 sp_make_double4(double x, double y, double z, double w) {
    simd_double4 v = { x, y, z, w };
    return v;
}

static inline double sp_max3(double a, double b, double c) {
    double m = a > b ? a : b;
    return m > c ? m : c;
}

static inline double sp_max4(double a, double b, double c, double d) {
    double m1 = a > b ? a : b;
    double m2 = c > d ? c : d;
    return m1 > m2 ? m1 : m2;
}

static inline simd_double3 sp_nan_double3(void) {
    return sp_make_double3(NAN, NAN, NAN);
}

static inline simd_double4 sp_nan_double4(void) {
    return sp_make_double4(NAN, NAN, NAN, NAN);
}

static inline SPRotation3D sp_rotation_nan(void) {
    SPRotation3D r = { sp_nan_double4() };
    return r;
}

static inline simd_double3 sp_normalize_double3(simd_double3 v, bool *out_is_zero) {
    if (!isfinite(v.x) || !isfinite(v.y) || !isfinite(v.z)) {
        *out_is_zero = false;
        return sp_nan_double3();
    }
    double max_abs = sp_max3(fabs(v.x), fabs(v.y), fabs(v.z));
    if (max_abs == 0.0) {
        *out_is_zero = true;
        return sp_make_double3(0.0, 0.0, 0.0);
    }
    *out_is_zero = false;
    simd_double3 scaled = sp_make_double3(v.x / max_abs, v.y / max_abs, v.z / max_abs);
    double len = sqrt(scaled.x * scaled.x + scaled.y * scaled.y + scaled.z * scaled.z);
    return sp_make_double3(scaled.x / len, scaled.y / len, scaled.z / len);
}

static inline simd_double4 sp_normalize_double4(simd_double4 v, bool *out_is_zero) {
    if (!isfinite(v.x) || !isfinite(v.y) || !isfinite(v.z) || !isfinite(v.w)) {
        *out_is_zero = false;
        return sp_nan_double4();
    }
    double max_abs = sp_max4(fabs(v.x), fabs(v.y), fabs(v.z), fabs(v.w));
    if (max_abs == 0.0) {
        *out_is_zero = true;
        return sp_make_double4(0.0, 0.0, 0.0, 0.0);
    }
    *out_is_zero = false;
    simd_double4 scaled = sp_make_double4(v.x / max_abs, v.y / max_abs, v.z / max_abs, v.w / max_abs);
    double len = sqrt(scaled.x * scaled.x + scaled.y * scaled.y + scaled.z * scaled.z + scaled.w * scaled.w);
    return sp_make_double4(scaled.x / len, scaled.y / len, scaled.z / len, scaled.w / len);
}

static inline SPAngle SPAngleMakeWithRadians(double radians) {
    SPAngle angle = { radians };
    return angle;
}

static inline SPAngle SPAngleMakeWithDegrees(double degrees) {
    SPAngle angle = { degrees * (sp_pi / 180.0) };
    return angle;
}

static inline double SPAngleGetDegrees(SPAngle angle) {
    return angle.radians * (180.0 / sp_pi);
}

static inline SPPoint3D SPPoint3DMake(double x, double y, double z) {
    SPPoint3D p = { sp_make_double3(x, y, z) };
    return p;
}

static inline SPVector3D SPVector3DMake(double x, double y, double z) {
    SPVector3D v = { sp_make_double3(x, y, z) };
    return v;
}

static inline SPSize3D SPSize3DMake(double width, double height, double depth) {
    SPSize3D s = { sp_make_double3(width, height, depth) };
    return s;
}

static inline SPRotationAxis3D SPRotationAxis3DMake(double x, double y, double z) {
    SPRotationAxis3D axis = { sp_make_double3(x, y, z) };
    return axis;
}

static inline SPRotation3D SPRotation3DMakeWithQuaternion(simd_quatd quaternion) {
    bool is_zero = false;
    simd_double4 unit = sp_normalize_double4(quaternion.vector, &is_zero);
    if (is_zero)
        return SPRotation3DIdentity;
    SPRotation3D r = { unit };
    return r;
}

static inline simd_quatd SPRotation3DGetQuaternion(SPRotation3D rotation) {
    bool is_zero = false;
    simd_double4 unit = sp_normalize_double4(rotation.vector, &is_zero);
    simd_quatd q = { is_zero ? SPRotation3DIdentity.vector : unit };
    return q;
}

static inline SPRotation3D SPRotation3DMakeWithAngleAxis(SPAngle angle, SPRotationAxis3D axis) {
    if (!isfinite(angle.radians))
        return sp_rotation_nan();
    bool is_zero = false;
    simd_double3 unit_axis = sp_normalize_double3(axis.vector, &is_zero);
    if (is_zero)
        return SPRotation3DIdentity;
    if (!isfinite(unit_axis.x) || !isfinite(unit_axis.y) || !isfinite(unit_axis.z))
        return sp_rotation_nan();
    simd_quatd q = simd_quaternion(angle.radians, unit_axis);
    return SPRotation3DMakeWithQuaternion(q);
}

static inline SPAngle SPRotation3DGetAngle(SPRotation3D rotation) {
    simd_quatd q = SPRotation3DGetQuaternion(rotation);
    if (!isfinite(q.vector.x) || !isfinite(q.vector.y) || !isfinite(q.vector.z) || !isfinite(q.vector.w))
        return SPAngleMakeWithRadians(NAN);
    double imag_len = sqrt(q.vector.x * q.vector.x + q.vector.y * q.vector.y + q.vector.z * q.vector.z);
    double w = fabs(q.vector.w);
    return SPAngleMakeWithRadians(2.0 * atan2(imag_len, w));
}

static inline SPRotationAxis3D SPRotation3DGetAxis(SPRotation3D rotation) {
    simd_quatd q = SPRotation3DGetQuaternion(rotation);
    if (!isfinite(q.vector.x) || !isfinite(q.vector.y) || !isfinite(q.vector.z) || !isfinite(q.vector.w)) {
        SPRotationAxis3D nan_axis = { sp_nan_double3() };
        return nan_axis;
    }
    bool is_zero = false;
    simd_double3 unit_imag = sp_normalize_double3(sp_make_double3(q.vector.x, q.vector.y, q.vector.z), &is_zero);
    if (is_zero)
        return SPRotationAxis3DMake(0.0, 0.0, 0.0);
    double sign = q.vector.w < 0.0 ? -1.0 : 1.0;
    SPRotationAxis3D axis = { sp_make_double3(unit_imag.x * sign, unit_imag.y * sign, unit_imag.z * sign) };
    return axis;
}

static inline SPRotation3D SPRotation3DMakeWithEulerAngles(SPEulerAngles euler_angles) {
    if (!isfinite(euler_angles.angles.x) || !isfinite(euler_angles.angles.y) || !isfinite(euler_angles.angles.z))
        return sp_rotation_nan();

    simd_quatd qx = simd_quaternion(euler_angles.angles.x, sp_make_double3(1.0, 0.0, 0.0));
    simd_quatd qy = simd_quaternion(euler_angles.angles.y, sp_make_double3(0.0, 1.0, 0.0));
    simd_quatd qz = simd_quaternion(euler_angles.angles.z, sp_make_double3(0.0, 0.0, 1.0));
    simd_quatd q;
    switch (euler_angles.order) {
    case SPEulerZXY:
        q = simd_mul(simd_mul(qz, qx), qy);
        break;
    case SPEulerXYZ:
        q = simd_mul(simd_mul(qx, qy), qz);
        break;
    default:
        return sp_rotation_nan();
    }
    return SPRotation3DMakeWithQuaternion(q);
}

static inline SPEulerAngles SPRotation3DGetEulerAngles(SPRotation3D rotation, SPEulerAngleOrder order) {
    simd_quatd q = SPRotation3DGetQuaternion(rotation);
    if (!isfinite(q.vector.x) || !isfinite(q.vector.y) || !isfinite(q.vector.z) || !isfinite(q.vector.w)) {
        SPEulerAngles nan_out = { sp_nan_double3(), order };
        return nan_out;
    }

    simd_double3x3 m = simd_matrix3x3(q);
    double m00 = m.columns[0].x, m10 = m.columns[0].y, m20 = m.columns[0].z;
    double m01 = m.columns[1].x, m11 = m.columns[1].y, m21 = m.columns[1].z;
    double m02 = m.columns[2].x, m12 = m.columns[2].y, m22 = m.columns[2].z;
    const double gimbal_threshold = 1.0 - 1e-12;
    double x = 0.0, y = 0.0, z = 0.0;

    switch (order) {
    case SPEulerZXY: {
        double sx = sp_clamp(m21, -1.0, 1.0);
        x = asin(sx);
        if (fabs(sx) < gimbal_threshold) {
            y = atan2(-m20, m22);
            z = atan2(-m01, m11);
        } else {
            y = 0.0;
            z = atan2(m10, m00);
        }
        break;
    }
    case SPEulerXYZ: {
        double sy = sp_clamp(m02, -1.0, 1.0);
        y = asin(sy);
        if (fabs(sy) < gimbal_threshold) {
            x = atan2(-m12, m22);
            z = atan2(-m01, m00);
        } else {
            z = 0.0;
            x = (sy > 0.0) ? atan2(m10, m11) : -atan2(m10, m11);
        }
        break;
    }
    default: {
        SPEulerAngles invalid_out = { sp_nan_double3(), order };
        return invalid_out;
    }
    }

    SPEulerAngles out = { sp_make_double3(x, y, z), order };
    return out;
}

#ifdef __cplusplus
}
#endif

#endif
