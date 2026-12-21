#!/usr/bin/env python3
# Copyright (C) 2026 Lubos Dolezel
"""Checks a built InternalSwiftProtobuf, SwiftASN1Internal or CollectionsInternal framework binary against the export
names of the library it replaces (overlays/<Name>/exports/names-*.txt, names only), like
argumentparserinternal-exports.py does for ArgumentParserInternal.

usage: internal-swift-exports.py <InternalSwiftProtobuf|SwiftASN1Internal|CollectionsInternal> <binary> [<llvm-nm>]

A built framework is not expected to match every name: swift-protobuf, swift-asn1 and swift-collections come from an
upstream tag, not from the build of the original library. The names that the binary lacks may number at most the
allowance of the library (the count measured for the provisional tag, see its PROVENANCE.md); the first ones are
printed. The test also fails when a symbol of a hidden module is exported.

Only symbol names are read (llvm-nm), no code.
"""
import glob
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))

# allowance: names of the original that may be missing (measured with the provisional tag, evolution build);
# hidden: substrings of mangled names that must not be exported.
LIBRARIES = {
    "InternalSwiftProtobuf": {"allowance": 43, "hidden": []},
    "SwiftASN1Internal": {"allowance": 37, "hidden": []},
    "CollectionsInternal": {"allowance": 26, "hidden": ["11_RopeModule", "28InternalCollectionsUtilities"]},
}


def main():
    if len(sys.argv) < 3 or sys.argv[1] not in LIBRARIES:
        print("usage: internal-swift-exports.py <%s> <binary> [<llvm-nm>]" % "|".join(LIBRARIES), file=sys.stderr)
        return 2
    name, binary = sys.argv[1], sys.argv[2]
    nm = sys.argv[3] if len(sys.argv) > 3 else "llvm-nm"
    info = LIBRARIES[name]
    required = []
    for part in sorted(glob.glob(os.path.join(HERE, "..", name, "exports", "names-*.txt"))):
        with open(part) as f:
            required += [line.strip() for line in f if line.strip()]
    if not required:
        print("FAIL: no export names found for %s" % name)
        return 1
    out = subprocess.run([nm, "--defined-only", "-g", binary], capture_output=True, text=True, check=True).stdout
    have = {line.split()[-1] for line in out.splitlines() if line.strip()}
    missing = [n for n in required if n not in have]
    extra = len(have - set(required))
    leaked = sorted(n for n in have for h in info["hidden"] if h in n)
    failed = False
    if len(missing) > info["allowance"]:
        failed = True
        for n in missing[:20]:
            print("FAIL: %s is not exported" % n)
    for n in leaked[:5]:
        print("FAIL: %s is exported, its module must be hidden" % n)
    if leaked:
        failed = True
    print("%s: %d of %d names missing (allowance %d), %d extra, %d hidden-module names exported"
          % (name, len(missing), len(required), info["allowance"], extra, len(leaked)))
    if failed:
        return 1
    print("PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
