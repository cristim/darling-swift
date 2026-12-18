// NSItemProvider.loadObject(ofClass:completionHandler:) from the Foundation overlay. It bridges to Darling's
// -loadObjectOfClass:completionHandler: (Foundation with the NSItemProvider representation registry).
// The first block probes the symbol by name with dlsym and compiles against any overlay: build with -DNO_DIRECT to run
// it against one that lacks the symbol, where it reports FAIL instead of dying at dyld. Exits non-zero on failure.
import Foundation

let marker = "FNDALL_ITEMPROVIDER_LOADOBJECT_MARKER_5b1d"
var failures = 0
func check(_ ok: Bool, _ what: String) {
	print("\(ok ? "PASS" : "FAIL"): \(what)")
	if !ok { failures += 1 }
}

let symbol = "$sSo14NSItemProviderC10FoundationE10loadObject7ofClass17completionHandlerSo10NSProgressCxm_yxSg_s5Error_pSgtcts21_ObjectiveCBridgeableRzSo0aB7Reading01_L5CTypeRpzlF"
check(dlsym(UnsafeMutableRawPointer(bitPattern: -2), symbol) != nil, "dlsym finds NSItemProvider.loadObject(ofClass:completionHandler:)")  // RTLD_DEFAULT

#if !NO_DIRECT
final class ProbeObject: NSObject, NSItemProviderReading {
	nonisolated(unsafe) static var instances = 0
	static var readableTypeIdentifiersForItemProvider: [String] { ["public.data"] }
	static func object(withItemProviderData data: Data, typeIdentifier: String) throws -> Self {
		instances += 1
		return Self()
	}
}
struct Probe: _ObjectiveCBridgeable {
	typealias _ObjectiveCType = ProbeObject
	func _bridgeToObjectiveC() -> ProbeObject { ProbeObject() }
	static func _forceBridgeFromObjectiveC(_ source: ProbeObject, result: inout Probe?) { result = Probe() }
	static func _conditionallyBridgeFromObjectiveC(_ source: ProbeObject, result: inout Probe?) -> Bool { result = Probe(); return true }
	static func _unconditionallyBridgeFromObjectiveC(_ source: ProbeObject?) -> Probe { Probe() }
}

func load(_ provider: NSItemProvider) -> (Probe?, NSError?) {
	let done = DispatchSemaphore(value: 0)
	nonisolated(unsafe) var object: Probe?
	nonisolated(unsafe) var error: NSError?
	_ = provider.loadObject(ofClass: Probe.self) { o, e in
		object = o
		error = e as NSError?
		done.signal()
	}
	_ = done.wait(timeout: .now() + 5)
	return (object, error)
}

let empty = load(NSItemProvider(item: nil, typeIdentifier: nil))
check(empty.0 == nil, "a provider without representations yields no object")
check(empty.1 != nil && empty.1?.domain() == NSItemProviderErrorDomain, "and an NSItemProviderErrorDomain error")

let provider = NSItemProvider()
provider.registerDataRepresentation(forTypeIdentifier: "public.data", visibility: .all) { completion in
	completion(Data([1, 2, 3]), nil)
	return nil
}
let loaded = load(provider)
check(loaded.0 != nil && loaded.1 == nil, "a registered data representation loads an object")
check(ProbeObject.instances == 1, "objectWithItemProviderData ran once")
#endif
print(marker)
exit(failures == 0 ? 0 : 1)
