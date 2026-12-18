// UTType's private device-type statics (_mac, _iPad, ...): identifier, declared state and conformance as observed on
// macOS 26.1 (probe X90). Marker: uti-device-types-x90. Exits non-zero on failure.

import Foundation
import UniformTypeIdentifiers

var failures = 0
func check(_ ok: Bool, _ what: String) {
	print("\(ok ? "PASS" : "FAIL"): \(what)")
	if !ok { failures += 1 }
}

print("uti-device-types-x90")
let cases: [(String, UTType, String, [String])] = [
	("_mac", UTType._mac, "com.apple.mac", ["com.apple.device", "public.computer", "public.device"]),
	("_iPad", UTType._iPad, "com.apple.ipad", ["com.apple.device", "com.apple.ios-device", "public.device"]),
	("_iPhone", UTType._iPhone, "com.apple.iphone", ["com.apple.device", "com.apple.ios-device", "public.device"]),
	("_iPodTouch", UTType._iPodTouch, "com.apple.ipod", ["com.apple.device", "com.apple.ios-device", "public.device"]),
	("_appleTV", UTType._appleTV, "com.apple.apple-tv", []),
	("_appleWatch", UTType._appleWatch, "com.apple.watch", []),
	("_appleVisionPro", UTType._appleVisionPro, "com.apple.visionpro", ["com.apple.device", "public.device"]),
	("_homePod", UTType._homePod, "com.apple.homepod", ["com.apple.device", "com.apple.ios-device", "public.device", "public.speaker"]),
]
for (name, type, identifier, supertypes) in cases {
	check(type.identifier == identifier, "\(name) is \(identifier)")
	check(type.isDeclared && !type.isDynamic, "\(name) is declared and not dynamic")
	check(!type.conforms(to: .data) && !type.conforms(to: .item) && !type.conforms(to: .content), "\(name) conforms to none of data, item, content")
	if !supertypes.isEmpty {
		let actual = Set(type.supertypes.map(\.identifier))
		check(Set(supertypes).isSubset(of: actual), "\(name) conforms to \(supertypes)")
	}
}
exit(failures == 0 ? 0 : 1)
