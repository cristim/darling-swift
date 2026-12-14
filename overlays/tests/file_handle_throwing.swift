// NSFileHandle's throwing write, read and seek methods through the Foundation overlay, under Darling.
import Foundation

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "ok:" : "FAIL:", label)
    if !condition { failures += 1 }
}

let path = NSTemporaryDirectory() + "file_handle_throwing-\(getpid()).txt"
FileManager.default.createFile(atPath: path, contents: nil)
defer { try? FileManager.default.removeItem(atPath: path) }

let handle = (NSFileHandle.fileHandleForUpdating(atPath: path) as! NSFileHandle)
do {
    try handle.write(contentsOf: Data("hello".utf8))
    check(try handle.offset() == 5, "write advances the offset")
    check(try handle.seekToEnd() == 5, "seekToEnd returns the size")
    try handle.seek(toOffset: 0)
    check(try handle.read(upToCount: 3) == Data("hel".utf8), "read(upToCount:)")
    check(try handle.readToEnd() == Data("lo".utf8), "readToEnd")
    check(try handle.readToEnd() == nil, "readToEnd at the end is nil")
} catch {
    check(false, "unexpected error \(error)")
}
try? handle.close()

// Writes to a closed or read-only handle throw NSCocoaErrorDomain 512 (NSFileWriteUnknownError) and raise no
// Objective-C exception (observed on macOS 26.1 with NSFileHandle(forReadingAtPath: "/dev/null")).
func writeFails(_ h: NSFileHandle, _ label: String) {
    do {
        try h.write(contentsOf: Data([1]))
        check(false, "\(label) throws")
    } catch let error as NSError {
        check(error.domain() == NSCocoaErrorDomain && error.code() == 512, "\(label) throws 512 (\(String(describing: error.domain())) \(error.code()))")
    }
}
writeFails(handle, "write after close")
let readOnly = (NSFileHandle.fileHandleForReading(atPath: path) as! NSFileHandle)
writeFails(readOnly, "write to a read-only handle")
let null = (NSFileHandle.fileHandleForReading(atPath: "/dev/null") as! NSFileHandle)
writeFails(null, "write to /dev/null opened for reading")
do { try null.close() } catch { check(false, "close does not throw") }
writeFails(null, "write after close on /dev/null")
try? readOnly.close()

print(failures == 0 ? "PASS: file handle throwing" : "FAILED: \(failures)")
exit(failures == 0 ? 0 : 1)
