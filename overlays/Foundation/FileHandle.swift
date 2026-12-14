// FileHandle's throwing read, write and seek methods, written from the public Foundation API documentation on top of
// the NSError-returning methods of Darling's NSFileHandle.

@_exported import Foundation // Clang module

extension NSFileHandle {
    /// Reads the data up to the end of file, or nil when there is none left.
    @available(macOS 10.15.4, iOS 13.4, watchOS 6.2, tvOS 13.4, *)
    @nonobjc
    public func readToEnd() throws -> Data? {
        return try read(upToCount: Int.max)
    }

    /// Reads at most `count` bytes, or returns nil at the end of file.
    @available(macOS 10.15.4, iOS 13.4, watchOS 6.2, tvOS 13.4, *)
    @nonobjc
    public func read(upToCount count: Int) throws -> Data? {
        guard count > 0 else { return nil }
        let data = try readDataUp(toLength: count) as Data
        return data.isEmpty ? nil : data
    }

    /// Writes the bytes of `data` at the current offset.
    @available(macOS 10.15.4, iOS 13.4, watchOS 6.2, tvOS 13.4, *)
    @nonobjc
    public func write<T: DataProtocol>(contentsOf data: T) throws {
        // `-writeData:` is the non-throwing variant and raises on failure; the importer keeps the
        // throwing `-writeData:error:` apart from it with a Void `error:` label.
        try write(Data(data), error: ())
    }

    /// The current offset in the file.
    @available(macOS 10.15.4, iOS 13.4, watchOS 6.2, tvOS 13.4, *)
    @nonobjc
    public func offset() throws -> UInt64 {
        var offset: UInt64 = 0
        try getOffset(&offset)
        return offset
    }

    /// Moves to the end of the file and returns the new offset.
    @available(macOS 10.15.4, iOS 13.4, watchOS 6.2, tvOS 13.4, *)
    @nonobjc
    @discardableResult
    public func seekToEnd() throws -> UInt64 {
        var offset: UInt64 = 0
        try seek(toEndReturningOffset: &offset)
        return offset
    }
}
