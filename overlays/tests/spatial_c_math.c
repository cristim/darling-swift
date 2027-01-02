// SPDX-License-Identifier: Apache-2.0
// Copyright (C) 2026 Darling Developers
//
// Standalone C math and layout test for Darling's clean-room Spatial shims.
// Build and run on host against Darling's simd headers:
//   clang -std=c11 -Wall -Wextra -Werror -Wpedantic -DNDEBUG \
//     -isystem <darling>/src/simd/include -Ioverlays/Spatial/shims \
//     overlays/tests/spatial_c_math.c -lm -o /tmp/spatial_c_math && /tmp/spatial_c_math

#include <math.h>
#include <stdalign.h>
#include <stdio.h>
#include <stdlib.h>

#include "DarlingSpatialShims.h"

#define TEST_PI 3.14159265358979323846

static int failures = 0;

#define CHECK(cond, msg)                                                   \
    do {                                                                   \
        if (!(cond)) {                                                     \
            fprintf(stderr, "FAIL %s:%d: %s\n", __FILE__, __LINE__, msg);  \
            failures++;                                                    \
        }                                                                  \
    } while (0)

static int near(double a, double b, double eps) {
    return fabs(a - b) <= eps;
}

static void check_vec3_near(simd_double3 a, simd_double3 b, double eps, const char *label) {
    if (!near(a.x, b.x, eps) || !near(a.y, b.y, eps) || !near(a.z, b.z, eps)) {
        fprintf(stderr, "FAIL %s: got (%.12f, %.12f, %.12f), want (%.12f, %.12f, %.12f)\n",
                label, a.x, a.y, a.z, b.x, b.y, b.z);
        failures++;
    }
}

static void check_quat_equiv(simd_quatd a, simd_quatd b, double eps, const char *label) {
    double dot = simd_dot(a.vector, b.vector);
    if (!near(fabs(dot), 1.0, eps)) {
        fprintf(stderr, "FAIL %s: |dot|=%.12f a=(%.9f,%.9f,%.9f,%.9f) b=(%.9f,%.9f,%.9f,%.9f)\n",
                label, fabs(dot),
                a.vector.x, a.vector.y, a.vector.z, a.vector.w,
                b.vector.x, b.vector.y, b.vector.z, b.vector.w);
        failures++;
    }
}

static int is_all_nan_vec3(simd_double3 v) {
    return isnan(v.x) && isnan(v.y) && isnan(v.z);
}

static int is_all_nan_vec4(simd_double4 v) {
    return isnan(v.x) && isnan(v.y) && isnan(v.z) && isnan(v.w);
}

static void test_layout(void) {
    CHECK(sizeof(SPRotation3D) == sizeof(simd_quatd), "SPRotation3D size");
    CHECK(alignof(SPRotation3D) == alignof(simd_quatd), "SPRotation3D align");
    CHECK(sizeof(SPPoint3D) == sizeof(simd_double3), "SPPoint3D size");
    CHECK(sizeof(SPVector3D) == sizeof(simd_double3), "SPVector3D size");
    CHECK(sizeof(SPSize3D) == sizeof(simd_double3), "SPSize3D size");
    CHECK(sizeof(SPRotationAxis3D) == sizeof(simd_double3), "SPRotationAxis3D size");
    CHECK(sizeof(SPAngle) == sizeof(double), "SPAngle size");
    CHECK(sizeof(SPEulerAngleOrder) == sizeof(uint32_t), "SPEulerAngleOrder size");
    CHECK(sizeof(SPEulerAngles) == 48, "SPEulerAngles size");
    CHECK(alignof(SPEulerAngles) == alignof(simd_double3), "SPEulerAngles align");
    CHECK(sizeof(SPPose3D) == 64, "SPPose3D size");
    CHECK(sizeof(SPAffineTransform3D) == sizeof(simd_double4x3), "SPAffineTransform3D size");
    CHECK(sizeof(SPProjectiveTransform3D) == sizeof(simd_double4x4), "SPProjectiveTransform3D size");
}

static void test_quaternion_init_and_get(void) {
    simd_quatd id = simd_quaternion(0.0, 0.0, 0.0, 1.0);
    SPRotation3D r_id = SPRotation3DMakeWithQuaternion(id);
    check_quat_equiv(SPRotation3DGetQuaternion(r_id), id, 1e-12, "identity");
    CHECK(near(SPRotation3DGetAngle(r_id).radians, 0.0, 1e-12), "identity angle");
    check_vec3_near(SPRotation3DGetAxis(r_id).vector, sp_make_double3(0.0, 0.0, 0.0), 1e-12, "identity axis");

    // Non-unit quaternion is normalized by both Make and Get.
    simd_quatd scaled = simd_quaternion(0.0, 3.0, 0.0, 3.0);
    SPRotation3D r_scaled = SPRotation3DMakeWithQuaternion(scaled);
    CHECK(near(simd_length(SPRotation3DGetQuaternion(r_scaled)), 1.0, 1e-12), "scaled length");
    CHECK(near(SPRotation3DGetAngle(r_scaled).radians, TEST_PI / 2.0, 1e-12), "scaled angle");
    check_vec3_near(SPRotation3DGetAxis(r_scaled).vector, sp_make_double3(0.0, 1.0, 0.0), 1e-12, "scaled axis");

    SPRotation3D r_raw_scaled = { sp_make_double4(0.0, 5.0, 0.0, 5.0) };
    CHECK(near(simd_length(SPRotation3DGetQuaternion(r_raw_scaled)), 1.0, 1e-12), "GetQuaternion normalizes raw");

    // Zero quaternion falls back to identity explicitly.
    simd_quatd zero = simd_quaternion(0.0, 0.0, 0.0, 0.0);
    SPRotation3D r_zero = SPRotation3DMakeWithQuaternion(zero);
    check_quat_equiv(SPRotation3DGetQuaternion(r_zero), id, 1e-12, "zero -> identity");

    SPRotation3D r_raw_zero = { sp_make_double4(0.0, 0.0, 0.0, 0.0) };
    check_quat_equiv(SPRotation3DGetQuaternion(r_raw_zero), id, 1e-12, "GetQuaternion zero -> identity");
}

static void test_extreme_magnitudes_and_nonfinite(void) {
    // Huge and tiny finite quaternions must not overflow/underflow.
    simd_quatd q_huge = simd_quaternion(1e200, 1e200, 0.0, 0.0);
    SPRotation3D r_huge = SPRotation3DMakeWithQuaternion(q_huge);
    double inv_sqrt2 = 1.0 / sqrt(2.0);
    CHECK(near(simd_length(SPRotation3DGetQuaternion(r_huge)), 1.0, 1e-12), "huge quat unit length");
    CHECK(near(SPRotation3DGetQuaternion(r_huge).vector.x, inv_sqrt2, 1e-12), "huge quat x");
    CHECK(near(SPRotation3DGetQuaternion(r_huge).vector.y, inv_sqrt2, 1e-12), "huge quat y");

    simd_quatd q_tiny = simd_quaternion(1e-200, 0.0, 1e-200, 0.0);
    SPRotation3D r_tiny = SPRotation3DMakeWithQuaternion(q_tiny);
    CHECK(near(simd_length(SPRotation3DGetQuaternion(r_tiny)), 1.0, 1e-12), "tiny quat unit length");
    CHECK(near(SPRotation3DGetQuaternion(r_tiny).vector.x, inv_sqrt2, 1e-12), "tiny quat x");
    CHECK(near(SPRotation3DGetQuaternion(r_tiny).vector.z, inv_sqrt2, 1e-12), "tiny quat z");

    // Extreme finite raw structs handled safely by GetQuaternion/GetAngle/GetAxis.
    SPRotation3D r_raw_huge = { sp_make_double4(0.0, 1e200, 0.0, 1e200) };
    CHECK(near(SPRotation3DGetAngle(r_raw_huge).radians, TEST_PI / 2.0, 1e-12), "raw huge angle");
    check_vec3_near(SPRotation3DGetAxis(r_raw_huge).vector, sp_make_double3(0.0, 1.0, 0.0), 1e-12, "raw huge axis");

    SPRotation3D r_raw_tiny = { sp_make_double4(0.0, 0.0, 1e-200, 1e-200) };
    CHECK(near(SPRotation3DGetAngle(r_raw_tiny).radians, TEST_PI / 2.0, 1e-12), "raw tiny angle");
    check_vec3_near(SPRotation3DGetAxis(r_raw_tiny).vector, sp_make_double3(0.0, 0.0, 1.0), 1e-12, "raw tiny axis");

    // Extreme finite axis magnitudes in MakeWithAngleAxis.
    SPRotation3D r_axis_huge = SPRotation3DMakeWithAngleAxis(SPAngleMakeWithDegrees(90.0),
                                                             SPRotationAxis3DMake(1e200, 1e200, 0.0));
    CHECK(near(SPAngleGetDegrees(SPRotation3DGetAngle(r_axis_huge)), 90.0, 1e-9), "huge axis angle");
    check_vec3_near(SPRotation3DGetAxis(r_axis_huge).vector,
                    sp_make_double3(inv_sqrt2, inv_sqrt2, 0.0), 1e-12, "huge axis dir");

    SPRotation3D r_axis_tiny = SPRotation3DMakeWithAngleAxis(SPAngleMakeWithDegrees(90.0),
                                                             SPRotationAxis3DMake(0.0, 1e-200, 1e-200));
    CHECK(near(SPAngleGetDegrees(SPRotation3DGetAngle(r_axis_tiny)), 90.0, 1e-9), "tiny axis angle");
    check_vec3_near(SPRotation3DGetAxis(r_axis_tiny).vector,
                    sp_make_double3(0.0, inv_sqrt2, inv_sqrt2), 1e-12, "tiny axis dir");

    // NaN and Inf inputs fail loud with all-NaN outputs (not partial NaN or identity).
    SPRotation3D r_nan = SPRotation3DMakeWithQuaternion(simd_quaternion((double)NAN, 0.0, 0.0, 1.0));
    CHECK(is_all_nan_vec4(r_nan.vector), "NaN quat -> all NaN");
    CHECK(isnan(SPRotation3DGetAngle(r_nan).radians), "NaN rotation angle");
    CHECK(is_all_nan_vec3(SPRotation3DGetAxis(r_nan).vector), "NaN rotation axis");
    CHECK(is_all_nan_vec3(SPRotation3DGetEulerAngles(r_nan, SPEulerXYZ).angles), "NaN rotation Euler XYZ -> all NaN");
    CHECK(is_all_nan_vec3(SPRotation3DGetEulerAngles(r_nan, SPEulerZXY).angles), "NaN rotation Euler ZXY -> all NaN");

    SPRotation3D r_inf = SPRotation3DMakeWithQuaternion(simd_quaternion((double)INFINITY, 0.0, 0.0, 1.0));
    CHECK(is_all_nan_vec4(r_inf.vector), "Inf quat -> all NaN");
    SPRotation3D r_ninf = SPRotation3DMakeWithQuaternion(simd_quaternion(0.0, -(double)INFINITY, 0.0, 0.0));
    CHECK(is_all_nan_vec4(r_ninf.vector), "-Inf quat -> all NaN");

    SPRotation3D r_inf_angle = SPRotation3DMakeWithAngleAxis(SPAngleMakeWithRadians(INFINITY),
                                                             SPRotationAxis3DMake(0.0, 1.0, 0.0));
    CHECK(is_all_nan_vec4(r_inf_angle.vector), "Inf angle -> all NaN");

    SPRotation3D r_inf_axis = SPRotation3DMakeWithAngleAxis(SPAngleMakeWithRadians(0.5),
                                                            SPRotationAxis3DMake(0.0, INFINITY, 0.0));
    CHECK(is_all_nan_vec4(r_inf_axis.vector), "Inf axis -> all NaN");
}

static void test_angle_axis_and_double_cover(void) {
    SPAngle angle = SPAngleMakeWithDegrees(120.0);
    SPRotationAxis3D axis = SPRotationAxis3DMake(1.0, 1.0, 1.0);
    SPRotation3D r = SPRotation3DMakeWithAngleAxis(angle, axis);

    CHECK(near(SPAngleGetDegrees(SPRotation3DGetAngle(r)), 120.0, 1e-9), "120deg angle");
    double inv_sqrt3 = 1.0 / sqrt(3.0);
    check_vec3_near(SPRotation3DGetAxis(r).vector,
                    sp_make_double3(inv_sqrt3, inv_sqrt3, inv_sqrt3), 1e-12, "120deg axis");

    // Negated quaternion (-q) represents the same rotation with canonical angle in [0, pi].
    simd_quatd neg_q = simd_negate(SPRotation3DGetQuaternion(r));
    SPRotation3D r_neg = SPRotation3DMakeWithQuaternion(neg_q);
    CHECK(near(SPAngleGetDegrees(SPRotation3DGetAngle(r_neg)), 120.0, 1e-9), "neg q angle");
    check_vec3_near(SPRotation3DGetAxis(r_neg).vector,
                    sp_make_double3(inv_sqrt3, inv_sqrt3, inv_sqrt3), 1e-12, "neg q axis");

    // Zero axis yields identity.
    SPRotation3D r_bad_axis = SPRotation3DMakeWithAngleAxis(angle, SPRotationAxis3DMake(0.0, 0.0, 0.0));
    check_quat_equiv(SPRotation3DGetQuaternion(r_bad_axis), SPRotation3DGetQuaternion(SPRotation3DIdentity), 1e-12, "zero axis");

    // Angle > pi canonicalizes to shortest arc (240 deg -> 120 deg about negated axis).
    SPRotation3D r_240 = SPRotation3DMakeWithAngleAxis(SPAngleMakeWithDegrees(240.0), SPRotationAxis3DMake(0.0, 0.0, 1.0));
    CHECK(near(SPAngleGetDegrees(SPRotation3DGetAngle(r_240)), 120.0, 1e-9), "240deg canonical angle");
    check_vec3_near(SPRotation3DGetAxis(r_240).vector, sp_make_double3(0.0, 0.0, -1.0), 1e-12, "240deg canonical axis");
}

static void test_euler_roundtrip_and_invalid(void) {
    const SPEulerAngleOrder orders[] = { SPEulerXYZ, SPEulerZXY };
    const simd_double3 cases[] = {
        { 0.3, -0.4, 0.7 },
        { -0.8, 0.5, -1.1 },
        { 0.2, TEST_PI / 2.0, -0.6 },         // exact gimbal lock for XYZ
        { 0.4, -TEST_PI / 2.0, 0.8 },         // exact negative gimbal lock for XYZ
        { TEST_PI / 2.0, 0.4, -0.5 },         // exact gimbal lock for ZXY
        { -TEST_PI / 2.0, -0.3, 0.9 },        // exact negative gimbal lock for ZXY
        { 0.2, TEST_PI / 2.0 - 1e-5, -0.6 },  // near gimbal lock for XYZ
        { 0.2, TEST_PI / 2.0 - 1e-7, -0.6 },  // very near gimbal lock for XYZ
        { 0.2, TEST_PI / 2.0 - 1e-9, -0.6 },  // inside threshold for XYZ
        { TEST_PI / 2.0 - 1e-7, 0.4, -0.5 },  // very near gimbal lock for ZXY
        { -TEST_PI / 2.0 + 1e-7, -0.3, 0.9 }, // negative near gimbal lock for ZXY
    };

    simd_double3 test_vec = sp_make_double3(0.37, -0.61, 0.70);
    for (size_t oi = 0; oi < sizeof(orders) / sizeof(orders[0]); ++oi) {
        for (size_t ci = 0; ci < sizeof(cases) / sizeof(cases[0]); ++ci) {
            SPEulerAngles in = { cases[ci], orders[oi] };
            SPRotation3D r = SPRotation3DMakeWithEulerAngles(in);
            SPEulerAngles back = SPRotation3DGetEulerAngles(r, orders[oi]);
            SPRotation3D r2 = SPRotation3DMakeWithEulerAngles(back);

            CHECK(back.order == orders[oi], "euler order preserved");
            check_quat_equiv(SPRotation3DGetQuaternion(r), SPRotation3DGetQuaternion(r2), 1e-6, "euler roundtrip");

            simd_double3 v1 = simd_act(SPRotation3DGetQuaternion(r), test_vec);
            simd_double3 v2 = simd_act(SPRotation3DGetQuaternion(r2), test_vec);
            check_vec3_near(v1, v2, 1e-6, "euler action roundtrip");
        }
    }

    // Verify matrix composition order explicitly: XYZ = Rx * Ry * Rz, ZXY = Rz * Rx * Ry.
    double ax = 0.35, ay = -0.5, az = 0.8;
    simd_quatd qx = simd_quaternion(ax, sp_make_double3(1.0, 0.0, 0.0));
    simd_quatd qy = simd_quaternion(ay, sp_make_double3(0.0, 1.0, 0.0));
    simd_quatd qz = simd_quaternion(az, sp_make_double3(0.0, 0.0, 1.0));

    SPEulerAngles e_xyz = { sp_make_double3(ax, ay, az), SPEulerXYZ };
    simd_double3 got_xyz = simd_act(SPRotation3DGetQuaternion(SPRotation3DMakeWithEulerAngles(e_xyz)), test_vec);
    simd_double3 want_xyz = simd_act(qx, simd_act(qy, simd_act(qz, test_vec)));
    check_vec3_near(got_xyz, want_xyz, 1e-12, "XYZ composition order");

    SPEulerAngles e_zxy = { sp_make_double3(ax, ay, az), SPEulerZXY };
    simd_double3 got_zxy = simd_act(SPRotation3DGetQuaternion(SPRotation3DMakeWithEulerAngles(e_zxy)), test_vec);
    simd_double3 want_zxy = simd_act(qz, simd_act(qx, simd_act(qy, test_vec)));
    check_vec3_near(got_zxy, want_zxy, 1e-12, "ZXY composition order");

    // Non-finite Euler inputs fail loud with all-NaN rotation.
    SPEulerAngles e_nan = { sp_make_double3(0.1, NAN, 0.3), SPEulerXYZ };
    CHECK(is_all_nan_vec4(SPRotation3DMakeWithEulerAngles(e_nan).vector), "NaN Euler input -> all NaN");
    SPEulerAngles e_inf = { sp_make_double3(INFINITY, 0.0, 0.0), SPEulerZXY };
    CHECK(is_all_nan_vec4(SPRotation3DMakeWithEulerAngles(e_inf).vector), "Inf Euler input -> all NaN");

    // Unknown SPEulerAngleOrder fails loud with all-NaN (must not silently fall back to XYZ).
    SPEulerAngleOrder bad_order = (SPEulerAngleOrder)99;
    SPEulerAngles e_bad = { sp_make_double3(ax, ay, az), bad_order };
    CHECK(is_all_nan_vec4(SPRotation3DMakeWithEulerAngles(e_bad).vector), "unknown order Make -> all NaN");
    SPEulerAngles got_bad = SPRotation3DGetEulerAngles(SPRotation3DMakeWithEulerAngles(e_xyz), bad_order);
    CHECK(is_all_nan_vec3(got_bad.angles), "unknown order Get -> all NaN");
    CHECK(got_bad.order == bad_order, "unknown order Get preserves caller order tag");
}

int main(void) {
    test_layout();
    test_quaternion_init_and_get();
    test_extreme_magnitudes_and_nonfinite();
    test_angle_axis_and_double_cover();
    test_euler_roundtrip_and_invalid();
    if (failures != 0) {
        fprintf(stderr, "FAILED: %d check(s) failed\n", failures);
        return EXIT_FAILURE;
    }
    printf("PASS: spatial_c_math\n");
    return EXIT_SUCCESS;
}
