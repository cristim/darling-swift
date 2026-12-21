// Copyright (C) 2026 Lubos Dolezel
//
// SwiftASN1Internal.framework is swift-asn1 built under that module name: an integer and an object identifier
// round-trip through DER, and the two version symbols of the original library resolve. Guest test stub: written
// without a compile, to be built and run by the compile step.
import Foundation
import SwiftASN1Internal

var failures = 0
func check(_ condition: Bool, _ message: String) {
    if !condition { print("FAIL: \(message)"); failures += 1 }
}

do {
    var serializer = DER.Serializer()
    try serializer.serialize(300)
    check(serializer.serializedBytes == [0x02, 0x02, 0x01, 0x2C], "integer encoding is \(serializer.serializedBytes)")
    let integer = try Int(derEncoded: try DER.parse(serializer.serializedBytes))
    check(integer == 300, "integer round trip")

    let commonName: ASN1ObjectIdentifier = [2, 5, 4, 3]
    var oidSerializer = DER.Serializer()
    try oidSerializer.serialize(commonName)
    check(oidSerializer.serializedBytes == [0x06, 0x03, 0x55, 0x04, 0x03], "OID encoding is \(oidSerializer.serializedBytes)")
    check(try ASN1ObjectIdentifier(derEncoded: try DER.parse(oidSerializer.serializedBytes)) == commonName, "OID round trip")

    do {
        _ = try DER.parse([0x02, 0x05, 0x01])
        check(false, "a truncated element must not parse")
    } catch is ASN1Error {
    }
} catch {
    check(false, "unexpected error: \(error)")
}

for symbol in ["SwiftASN1InternalVersionNumber", "SwiftASN1InternalVersionString"] {
    check(dlsym(UnsafeMutableRawPointer(bitPattern: -2), symbol) != nil, "\(symbol) is exported")
}

if failures == 0 { print("PASS") }
exit(failures == 0 ? 0 : 1)
