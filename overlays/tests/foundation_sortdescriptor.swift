// Copyright (C) 2026 Lubos Dolezel

// SortDescriptor, String.StandardComparator and the NSSortDescriptor bridge through the Foundation overlay, under Darling.
// Origin of the types: apple/swift-foundation FoundationInternationalization/String at swift-6.3.3-RELEASE, compiled through
// overlays/Foundation/sort-rewrite.cmake. Asserts evaluation results and lexical orderings only: the locale-dependent order
// of .localized/.localizedStandard and the NSSortDescriptor selector strings wait for Mac probe data (plan P1, P2).
// Expected output: "PASS: foundation_sortdescriptor". Failures print "FAIL:" lines and exit 1.
import Foundation

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "ok:" : "FAIL:", label)
    if !condition { failures += 1 }
}

// @objc properties are required: SortDescriptor.init(keyPath) reads the KVC name through KeyPath._kvcKeyPathString.
final class Person: NSObject, @unchecked Sendable {
    @objc dynamic var name: String
    @objc dynamic var nickname: String?
    @objc dynamic var born: Date?
    @objc dynamic var rank: Int

    init(_ name: String, nickname: String? = nil, born: Date? = nil, rank: Int) {
        self.name = name
        self.nickname = nickname
        self.born = born
        self.rank = rank
    }
}

struct Plain: Sendable {
    var name: String
}

let early = Date(timeIntervalSince1970: 1_000_000)
let middle = Date(timeIntervalSince1970: 2_000_000)
let late = Date(timeIntervalSince1970: 3_000_000)

let alice = Person("Alice", nickname: "al", born: middle, rank: 2)
let bob = Person("bob", nickname: "bo", born: late, rank: 3)
let carol = Person("carol", nickname: "ca", born: early, rank: 1)
let people = [carol, alice, bob]
func names(_ list: [Person]) -> [String] { list.map(\.name) }

// Row 2: SortDescriptor conforms to SortComparator (a generic function accepts it).
func sorted<C: SortComparator>(_ list: [C.Compared], by comparator: C) -> [C.Compared] { list.sorted(using: comparator) }

// Rows 1, 3, 5: String key path with a StandardComparator and an order.
// .lexical compares by code point: "Alice" (0x41) sorts before "bob" and "carol".
let lexical = SortDescriptor(\Person.name, comparator: String.StandardComparator.lexical, order: .forward)
check(names(sorted(people, by: lexical)) == ["Alice", "bob", "carol"], "SortDescriptor(String, .lexical, .forward)")
let lexicalReverse = SortDescriptor(\Person.name, comparator: .lexical, order: .reverse)
check(names(people.sorted(using: lexicalReverse)) == ["carol", "bob", "Alice"], "SortDescriptor(String, .lexical, .reverse)")
check(lexical.order == .forward && lexicalReverse.order == .reverse, "SortDescriptor.order")
check(lexical.compare(alice, bob) == .orderedAscending && lexical.compare(bob, alice) == .orderedDescending
    && lexical.compare(alice, alice) == .orderedSame, "SortDescriptor.compare")

// Row 4: .localizedStandard exists and orders distinct lower-case words alphabetically in any locale.
let words = [Person("pear", rank: 1), Person("apple", rank: 2), Person("mango", rank: 3)]
let standard = SortDescriptor(\Person.name, comparator: String.StandardComparator.localizedStandard, order: .forward)
check(names(words.sorted(using: standard)) == ["apple", "mango", "pear"], "SortDescriptor(String, .localizedStandard)")
let localized = SortDescriptor(\Person.name, comparator: String.StandardComparator.localized, order: .reverse)
check(names(words.sorted(using: localized)) == ["pear", "mango", "apple"], "SortDescriptor(String, .localized, .reverse)")
check(String.StandardComparator.localizedStandard.compare("apple", "pear") == .orderedAscending, "StandardComparator.localizedStandard.compare")
check(String.StandardComparator.lexical.compare("a", "a") == .orderedSame, "StandardComparator.lexical equal strings")

// Row 6: String? key path.
let nick = SortDescriptor(\Person.nickname, comparator: String.StandardComparator.lexical, order: .forward)
check(names(people.sorted(using: nick)) == ["Alice", "bob", "carol"], "SortDescriptor(String?, .lexical)")

// Row 7: Date? key path (all values non-nil: where nil sorts waits for probe P4).
let born = SortDescriptor(\Person.born, order: .forward)
check(names(people.sorted(using: born)) == ["carol", "Alice", "bob"], "SortDescriptor(Date?) forward")
check(names(people.sorted(using: SortDescriptor(\Person.born, order: .reverse))) == ["bob", "Alice", "carol"], "SortDescriptor(Date?) reverse")

// A numeric key path, and a list of descriptors where the first one ties.
let rank = SortDescriptor(\Person.rank, order: .reverse)
check(names(people.sorted(using: rank)) == ["bob", "Alice", "carol"], "SortDescriptor(Int) reverse")
let tied = [Person("x", rank: 1), Person("a", rank: 1), Person("m", rank: 0)]
check(names(tied.sorted(using: [SortDescriptor(\Person.rank), lexical])) == ["m", "a", "x"], "descriptor list breaks ties with the second descriptor")

// Row 8: NSSortDescriptor(SortDescriptor).
let bridged = NSSortDescriptor(lexicalReverse)
check(bridged.key == "name" && !bridged.ascending, "NSSortDescriptor(SortDescriptor) key and ascending")
check(NSSortDescriptor(lexical).ascending, "NSSortDescriptor(SortDescriptor) forward is ascending")
let viaNS = (NSArray(array: people).sortedArray(using: [NSSortDescriptor(lexical)]) as? [Person]) ?? []
check(names(viaNS) == ["Alice", "bob", "carol"], "NSArray sorted with the bridged lexical descriptor")

// Round trip: SortDescriptor(NSSortDescriptor, comparing:).
let back = SortDescriptor(NSSortDescriptor(key: "name", ascending: false, selector: #selector(NSString.compare(_:))), comparing: Person.self)
check(back != nil && back?.order == .reverse, "SortDescriptor(NSSortDescriptor, comparing:) order")
check(back.map { names(people.sorted(using: $0)) } == ["carol", "bob", "Alice"], "SortDescriptor(NSSortDescriptor, comparing:) sorts")

// Codable: an NSObject descriptor survives JSON; a non-NSObject one cannot be encoded.
let json = JSONEncoder()
if let data = try? json.encode(lexicalReverse), let decoded = try? JSONDecoder().decode(SortDescriptor<Person>.self, from: data) {
    check(decoded.order == .reverse && names(people.sorted(using: decoded)) == ["carol", "bob", "Alice"], "Codable round trip of an NSObject descriptor")
} else {
    check(false, "Codable round trip of an NSObject descriptor")
}

// A non-NSObject descriptor (Comparable key path) sorts but has no key string.
let plain = SortDescriptor(\Plain.name, order: .forward)
check(plain.keyPath != nil, "non-NSObject descriptor keeps its key path")
check([Plain(name: "b"), Plain(name: "a")].sorted(using: plain).map(\.name) == ["a", "b"], "non-NSObject descriptor sorts")
check((try? json.encode(plain)) == nil, "encoding a non-NSObject descriptor throws")

if failures == 0 {
    print("PASS: foundation_sortdescriptor")
} else {
    print("FAILURES:", failures)
    exit(1)
}
