// NSDiffableDataSourceSnapshot <-> NSDiffableDataSourceSnapshotReference bridging, under Darling (needs the AppKit
// overlay and Darling's NSDiffableDataSourceSnapshot class).
import AppKit

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "ok:" : "FAIL:", label)
    if !condition { failures += 1 }
}

typealias Snapshot = NSDiffableDataSourceSnapshot<String, Int>

var snapshot = Snapshot()
snapshot.appendSections(["a", "b", "c"])
snapshot.appendItems([1, 2, 3], toSection: "a")
snapshot.appendItems([4], toSection: "b")

let reference = snapshot as NSDiffableDataSourceSnapshotReference
check(reference.numberOfSections == 3 && reference.numberOfItems == 4, "to Objective-C: counts")
check((reference.sectionIdentifiers as? [String]) == ["a", "b", "c"], "to Objective-C: section identifiers, empty section kept")
check((reference.itemIdentifiers as? [Int]) == [1, 2, 3, 4], "to Objective-C: item identifiers in order")
check((reference.itemIdentifiers(inSectionWithIdentifier: "b") as? [Int]) == [4], "to Objective-C: items of a section")

let back = Snapshot._unconditionallyBridgeFromObjectiveC(reference)
check(back.sectionIdentifiers == ["a", "b", "c"] && back.itemIdentifiers == [1, 2, 3, 4], "round trip keeps sections and items")
check(back.itemIdentifiers(inSection: "a") == [1, 2, 3] && back.itemIdentifiers(inSection: "c") == [], "round trip keeps the section of each item")

let dynamic = reference as? Snapshot
check(dynamic?.itemIdentifiers == [1, 2, 3, 4], "dynamic cast from the Objective-C class")
check((reference as? NSDiffableDataSourceSnapshot<String, String>) == nil, "a snapshot of other identifier types does not cast")
check(Snapshot._unconditionallyBridgeFromObjectiveC(nil).numberOfSections == 0, "nil bridges to an empty snapshot")

var empty: Snapshot?
check(Snapshot._conditionallyBridgeFromObjectiveC(reference, result: &empty) && empty?.numberOfItems == 4, "conditional bridge fills the result")

if failures != 0 { exit(1) }
