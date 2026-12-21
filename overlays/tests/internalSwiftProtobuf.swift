// Copyright (C) 2026 Lubos Dolezel
//
// InternalSwiftProtobuf.framework is swift-protobuf built under that module name: a message round-trips through the
// binary and JSON encodings, and a message written with the length-delimited stream API (the NSInputStream and
// NSOutputStream rewrite of overlays/InternalSwiftProtobuf) reads back. Guest test stub: written without a compile,
// to be built and run by the compile step.
import Foundation
import InternalSwiftProtobuf

var failures = 0
func check(_ condition: Bool, _ message: String) {
    if !condition { print("FAIL: \(message)"); failures += 1 }
}

do {
    var stamp = Google_Protobuf_Timestamp()
    stamp.seconds = 1
    stamp.nanos = 500_000_000

    let bytes: [UInt8] = try stamp.serializedBytes()
    let decoded = try Google_Protobuf_Timestamp(serializedBytes: bytes)
    check(decoded == stamp, "binary round trip")
    check(bytes == [0x08, 0x01, 0x10, 0x80, 0xCA, 0xB5, 0xEE, 0x01], "binary encoding is \(bytes)")

    check(try stamp.jsonString() == "\"1970-01-01T00:00:01.500Z\"", "JSON encoding")
    check(try Google_Protobuf_Timestamp(jsonString: "\"1970-01-01T00:00:01.500Z\"") == stamp, "JSON decoding")

    let output = OutputStream(toMemory: ())
    output.open()
    try BinaryDelimited.serialize(message: stamp, to: output)
    try BinaryDelimited.serialize(message: stamp, to: output)
    output.close()
    let written = output.property(forKey: .dataWrittenToMemoryStreamKey) as? Data ?? Data()
    check(written.count == 2 * (1 + bytes.count), "delimited stream is \(written.count) bytes")

    let input = InputStream(data: written)
    input.open()
    let first = try BinaryDelimited.parse(messageType: Google_Protobuf_Timestamp.self, from: input)
    let second = try BinaryDelimited.parse(messageType: Google_Protobuf_Timestamp.self, from: input)
    input.close()
    check(first == stamp && second == stamp, "delimited stream round trip")
} catch {
    check(false, "unexpected error: \(error)")
}

if failures == 0 { print("PASS") }
exit(failures == 0 ? 0 : 1)
