// Copyright (C) 2026 Lubos Dolezel
//
// JSONEncoder writes keys in the order they were encoded (as macOS does) unless .sortedKeys is set. Covers nested
// keyed containers, unkeyed containers of keyed ones, superEncoder and re-requested containers.

import Foundation

var failures = 0
func expect(_ actual: String, _ expected: String, _ label: String) {
    if actual == expected { return }
    print("FAIL", label, "\n  actual:   ", actual, "\n  expected: ", expected)
    failures += 1
}

struct Key: CodingKey {
    var stringValue: String
    var intValue: Int? { nil }
    init(_ s: String) { stringValue = s }
    init?(stringValue: String) { self.stringValue = stringValue }
    init?(intValue: Int) { nil }
}

struct Item: Encodable {
    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: Key.self)
        try c.encode(2, forKey: Key("y"))
        try c.encode(1, forKey: Key("b"))
    }
}

struct Sample: Encodable {
    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: Key.self)
        try c.encode("zed", forKey: Key("z"))
        try c.encode("ay", forKey: Key("a"))
        try c.encode("em", forKey: Key("m"))
        var nested = c.nestedContainer(keyedBy: Key.self, forKey: Key("n"))
        try nested.encode(true, forKey: Key("q"))
        try nested.encode(false, forKey: Key("c"))
        var list = c.nestedUnkeyedContainer(forKey: Key("l"))
        try list.encode(Item())
        var inner = list.nestedContainer(keyedBy: Key.self)
        try inner.encode(3, forKey: Key("t"))
        try inner.encode(4, forKey: Key("e"))
        // Re-encoding a key keeps its first position.
        try c.encode("again", forKey: Key("z"))
        // The super encoder's value is written when it goes away, after "s" below, but keeps its place.
        do {
            let sup = c.superEncoder(forKey: Key("p"))
            var sc = sup.container(keyedBy: Key.self)
            try sc.encode(9, forKey: Key("w"))
            try sc.encode(8, forKey: Key("d"))
        }
        try c.encode(0, forKey: Key("s"))
    }
}

let encoder = JSONEncoder()
let json = String(decoding: try encoder.encode(Sample()), as: UTF8.self)
expect(json, #"{"z":"again","a":"ay","m":"em","n":{"q":true,"c":false},"l":[{"y":2,"b":1},{"t":3,"e":4}],"p":{"w":9,"d":8},"s":0}"#, "encode order")

encoder.outputFormatting = .sortedKeys
let sorted = String(decoding: try encoder.encode(Sample()), as: UTF8.self)
expect(sorted, #"{"a":"ay","l":[{"b":1,"y":2},{"e":4,"t":3}],"m":"em","n":{"c":false,"q":true},"p":{"d":8,"w":9},"s":0,"z":"again"}"#, "sortedKeys")

encoder.outputFormatting = [.prettyPrinted]
let pretty = String(decoding: try encoder.encode(Item()), as: UTF8.self)
expect(pretty, "{\n  \"y\" : 2,\n  \"b\" : 1\n}", "prettyPrinted")

// A live super encoder for a key, then a keyed nested container for the same key, must not trap; the container's
// content stays (the encoder is kept alive past encode, so its deinit does not overwrite it).
var keptSuper: Encoder?
struct SuperThenNested: Encodable {
    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: Key.self)
        keptSuper = c.superEncoder(forKey: Key("k"))
        var n = c.nestedContainer(keyedBy: Key.self, forKey: Key("k"))
        try n.encode(1, forKey: Key("v"))
    }
}
expect(String(decoding: try JSONEncoder().encode(SuperThenNested()), as: UTF8.self), #"{"k":{"v":1}}"#, "super then nested")
keptSuper = nil

// A super encoder that is still alive when encoding finishes writes nothing for its key (as swift-foundation).
struct Unresolved: Encodable {
    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: Key.self)
        try c.encode(1, forKey: Key("a"))
        let held = c.superEncoder(forKey: Key("u"))
        try c.encode(2, forKey: Key("b"))
        withExtendedLifetime(held) {}
        leaked = held
    }
}
var leaked: Encoder?
expect(String(decoding: try JSONEncoder().encode(Unresolved()), as: UTF8.self), #"{"a":1,"b":2}"#, "unresolved super encoder")
leaked = nil

// Slashes and pretty-printed nesting.
struct Nested: Encodable {
    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: Key.self)
        try c.encode("a/b", forKey: Key("p"))
        var n = c.nestedContainer(keyedBy: Key.self, forKey: Key("o"))
        try n.encode(1, forKey: Key("y"))
        try n.encode([1, 2], forKey: Key("x"))
    }
}
let plain = JSONEncoder()
expect(String(decoding: try plain.encode(Nested()), as: UTF8.self), #"{"p":"a\/b","o":{"y":1,"x":[1,2]}}"#, "slash escaped")
plain.outputFormatting = [.withoutEscapingSlashes, .prettyPrinted]
expect(String(decoding: try plain.encode(Nested()), as: UTF8.self),
       "{\n  \"p\" : \"a/b\",\n  \"o\" : {\n    \"y\" : 1,\n    \"x\" : [\n      1,\n      2\n    ]\n  }\n}", "pretty nested")

// Dictionaries still encode (their order is the dictionary's) and round-trip.
let decoded = try JSONDecoder().decode([String: Int].self, from: try JSONEncoder().encode(["x": 1, "w": 2]))
expect("\(decoded["x"]!)\(decoded["w"]!)", "12", "dictionary round trip")

print(failures == 0 ? "PASS json encoder key order" : "FAILED")
exit(failures == 0 ? 0 : 1)
