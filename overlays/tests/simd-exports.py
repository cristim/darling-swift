#!/usr/bin/env python3
"""Checks that a built libswiftsimd.dylib exports every name in simd-exports.txt: the exports of the Swift 5.2.2
simd overlay, the quaternion Hashable names and _descriptionAsArray.

usage: simd-exports.py <path to libswiftsimd.dylib> [<llvm-nm>]

Only symbol names are read (llvm-nm), no code.
"""
import os
import subprocess
import sys


def main():
    if len(sys.argv) < 2:
        print("usage: simd-exports.py <binary> [<llvm-nm>]", file=sys.stderr)
        return 2
    nm = sys.argv[2] if len(sys.argv) > 2 else "llvm-nm"
    out = subprocess.run([nm, "--defined-only", "-g", sys.argv[1]], capture_output=True, text=True, check=True).stdout
    have = {line.split()[-1] for line in out.splitlines() if line.strip()}
    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "simd-exports.txt")) as f:
        required = f.read().split()
    missing = [n for n in required if n not in have]
    for n in missing:
        print("FAIL: %s is not exported" % n)
    if missing or not required:
        print("FAIL: %d of %d names missing" % (len(missing), len(required)))
        return 1
    print("PASS: all %d names are exported" % len(required))
    return 0


if __name__ == "__main__":
    sys.exit(main())
