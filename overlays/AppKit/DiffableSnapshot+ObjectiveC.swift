@_exported import Foundation

// Bridging to the Objective-C class that Swift imports as NSDiffableDataSourceSnapshotReference (its C name is
// NSDiffableDataSourceSnapshot, which is the name in the mangled bridge entry points). Provenance: the public module
// interface of the macOS 26 SDK lists the _ObjectiveCBridgeable conformance and its entry points (declarations only).
// Not carried over: the reloaded section and item marks of the Reference, which the struct does not record.
extension NSDiffableDataSourceSnapshot: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSDiffableDataSourceSnapshotReference

    public func _bridgeToObjectiveC() -> NSDiffableDataSourceSnapshotReference {
        let reference = NSDiffableDataSourceSnapshotReference()
        reference.appendSections(withIdentifiers: sectionIdentifiers)
        for section in sectionIdentifiers {
            let items = itemIdentifiers(inSection: section)
            if !items.isEmpty { reference.appendItems(withIdentifiers: items, intoSectionWithIdentifier: section) }
        }
        return reference
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSDiffableDataSourceSnapshotReference,
                                                  result: inout NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>?) {
        if !_conditionallyBridgeFromObjectiveC(source, result: &result) {
            preconditionFailure("Cannot bridge a snapshot whose identifiers are not \(SectionIdentifierType.self) and \(ItemIdentifierType.self)")
        }
    }

    public static func _conditionallyBridgeFromObjectiveC(_ source: NSDiffableDataSourceSnapshotReference,
                                                          result: inout NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>?) -> Bool {
        var snapshot = NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>()
        guard let sections = source.sectionIdentifiers as? [SectionIdentifierType] else { return false }
        snapshot.appendSections(sections)
        for section in sections {
            guard let items = source.itemIdentifiers(inSectionWithIdentifier: section) as? [ItemIdentifierType] else { return false }
            snapshot.appendItems(items, toSection: section)
        }
        result = snapshot
        return true
    }

    /// A `nil` reference gives an empty snapshot.
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSDiffableDataSourceSnapshotReference?) -> NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType> {
        guard let source = source else { return NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>() }
        var result: NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>?
        _forceBridgeFromObjectiveC(source, result: &result)
        return result!
    }
}
