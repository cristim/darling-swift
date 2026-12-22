// GeoToolbox: PlaceDescriptor, with the values of guest probes G-XM10 to G-XM13 of Apple's library.
// Needs a CoreLocation whose CLLocation has its accessors and NSSecureCoding. Marker: SWIFTOVL-GEOTOOLBOX-9D2E.
import Darwin
import Foundation
import GeoToolbox

typealias D = PlaceDescriptor
typealias R = PlaceDescriptor.PlaceRepresentation

let marker = "SWIFTOVL-GEOTOOLBOX-9D2E"
var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "ok:" : "FAIL:", label)
    if !condition { failures += 1 }
}

// Which GeoToolbox this process uses, for the guest verdict.
var image = Dl_info()
if let symbol = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "$s10GeoToolbox15PlaceDescriptorVMa"),
    dladdr(symbol, &image) != 0 {
    print("LOADED: \(marker): \(String(cString: image.dli_fname))")
}

let c = CLLocationCoordinate2D(latitude: 1.5, longitude: -2.25)
func location(_ altitude: Double = 3, _ accuracy: Double = 4, _ time: Double = 8) -> CLLocation {
    CLLocation(coordinate: c, altitude: altitude, horizontalAccuracy: accuracy, verticalAccuracy: 5,
        timestamp: Date(timeIntervalSinceReferenceDate: time))
}

// Equality (G-XM11).
let a = location()
check(R.deviceLocation(a) == .deviceLocation(a), "same location object")
check(R.deviceLocation(a) != .deviceLocation(location()), "equal-valued location objects differ")
check(R.deviceLocation(a) != .deviceLocation(location(9)), "altitude differs")
check(R.coordinate(.init(latitude: 0, longitude: 0)) == .coordinate(.init(latitude: -0.0, longitude: 0)), "zero sign")
let nan = CLLocationCoordinate2D(latitude: .nan, longitude: 0)
check(R.coordinate(nan) != .coordinate(nan), "nan")
check(R.coordinate(.init(latitude: 0, longitude: 180)) != .coordinate(.init(latitude: 0, longitude: -180)), "180/-180")
check(R.address("a") != .coordinate(c), "case differs")
let x = D(representations: [.address("a"), .coordinate(c)], commonName: "n")
check(x == D(representations: [.address("a"), .coordinate(c)], commonName: "n"), "same descriptor")
check(x != D(representations: [.coordinate(c), .address("a")], commonName: "n"), "order matters")
check(x != D(representations: [.address("a"), .coordinate(c)], commonName: "m"), "name differs")
check(x != D(representations: [.address("a"), .coordinate(c)], commonName: "n",
    supportingRepresentations: [.serviceIdentifiers(["p": "i"])]), "supporting representations differ")
func service(_ identifiers: [String: String]) -> D {
    D(representations: [.address("a")], commonName: "n", supportingRepresentations: [.serviceIdentifiers(identifiers)])
}
check(service(["p": "i", "q": "j"]) == service(["q": "j", "p": "i"]), "identifier order")
check(service(["p": "i"]) != service(["p": "k"]), "identifier value differs")
check(service(["p": "i"]) != service(["p": "i", "q": "j"]), "extra identifier")

// Accessors (G-XM12).
let c1 = CLLocationCoordinate2D(latitude: 1, longitude: 2), c2 = CLLocationCoordinate2D(latitude: 3, longitude: 4)
func point(_ d: D, _ latitude: Double, _ longitude: Double) -> Bool {
    d.coordinate?.latitude == latitude && d.coordinate?.longitude == longitude
}
let empty = D(representations: [], commonName: "")
check(empty.address == nil && empty.coordinate == nil && empty.commonName == "", "empty descriptor")
let first = D(representations: [.address("a1"), .coordinate(c1), .address("a2"), .coordinate(c2)], commonName: nil)
check(first.address == "a1" && point(first, 1, 2), "first representation wins")
let device: CLLocation = CLLocation(latitude: 5, longitude: 6)
check(point(D(representations: [.deviceLocation(device)], commonName: nil), 5, 6), "device location coordinate")
check(point(D(representations: [.deviceLocation(device), .coordinate(c1)], commonName: nil), 5, 6), "device first")
let invalid = D(representations: [.address(""), .coordinate(.init(latitude: 200, longitude: 0))], commonName: nil)
check(invalid.address == "" && point(invalid, 200, 0), "invalid values kept")
let two = D(representations: [], commonName: nil,
    supportingRepresentations: [.serviceIdentifiers(["p": "1"]), .serviceIdentifiers(["p": "2", "q": "3"])])
check(two.serviceIdentifier(for: "p") == "1" && two.serviceIdentifier(for: "q") == "3", "service identifiers")
let blank = D(representations: [], commonName: nil, supportingRepresentations: [.serviceIdentifiers(["p": "", "": "z"])])
check(blank.serviceIdentifier(for: "p") == "" && blank.serviceIdentifier(for: "q") == nil, "empty identifier")

// Description (G-XM13).
func text(_ name: String, _ address: Bool, _ coordinate: Bool) -> String {
    "Place descriptor with CommonName: \(name) hasAddress: \(address) hasCoordinate: \(coordinate) hasMapKitIdentifier: false"
}
func description(_ representations: [R], _ name: String? = nil) -> String {
    String(describing: D(representations: representations, commonName: name))
}
check(description([]) == text("nil", false, false), "description, empty")
check(description([], "N") == text("Optional(\"N\")", false, false), "description, name")
check(description([.address("A")]) == text("nil", true, false), "description, address")
check(description([.coordinate(c)]) == text("nil", false, true), "description, coordinate")
check(description([.deviceLocation(a)]) == text("nil", false, true), "description, device location")
check(String(describing: R.address("A")) == "address(\"A\")", "representation description")

// Coded format (G-XM10).
let encoder = JSONEncoder()
encoder.outputFormatting = [.sortedKeys]
func json<T: Encodable>(_ value: T) -> String {
    do { return String(decoding: try encoder.encode(value), as: UTF8.self) } catch { return "\(error)" }
}
func decode<T: Decodable>(_ type: T.Type, _ source: String) throws -> T {
    try JSONDecoder().decode(type, from: Data(source.utf8))
}
check(json(R.address("1 Main St")) == "\"1 Main St\"", "address JSON")
check(json(R.coordinate(c)) == "{\"latitude\":1.5,\"longitude\":-2.25}", "coordinate JSON")
let identifiers = D.SupportingPlaceRepresentation.serviceIdentifiers(["com.example.a": "1", "b": "2"])
check(json(identifiers) == "{\"serviceIdentifiers\":{\"_0\":{\"b\":\"2\",\"com.example.a\":\"1\"}}}", "identifiers JSON")
let full = D(representations: [.address("x"), .coordinate(c)], commonName: "N",
    supportingRepresentations: [.serviceIdentifiers(["p": "i"])])
let fullJSON = "{\"commonName\":\"N\",\"internalSupportingRepresentations\":[],\"representations\":[\"x\","
    + "{\"latitude\":1.5,\"longitude\":-2.25}],\"supportingRepresentations\":[{\"serviceIdentifiers\":{\"_0\":{\"p\":\"i\"}}}]}"
check(json(full) == fullJSON, "descriptor JSON")
check((try? decode(D.self, fullJSON)) == full, "descriptor JSON round trip")
check(json(D(representations: [], commonName: nil))
    == "{\"internalSupportingRepresentations\":[],\"representations\":[],\"supportingRepresentations\":[]}", "minimal JSON")
do {
    _ = try encoder.encode(R.coordinate(nan))
    check(false, "nan is not encodable")
} catch EncodingError.invalidValue(_, let context) {
    check(context.codingPath.map(\.stringValue) == ["latitude"], "nan is not encodable")
} catch {
    check(false, "nan is not encodable")
}

let plist = PropertyListEncoder()
check((try? PropertyListDecoder().decode(D.self, from: plist.encode(full))) == full, "descriptor plist round trip")

// The element type of internalSupportingRepresentations is unknown; whatever was decoded is written back.
let kept = "{\"internalSupportingRepresentations\":[{\"k\":[1,-2,1.5,true,null,\"s\",18446744073709551615,{}]},[]],"
    + "\"representations\":[],\"supportingRepresentations\":[]}"
check((try? decode(D.self, kept)).map { json($0) } == kept, "internal representations survive JSON")

func failure<T: Decodable>(_ type: T.Type, _ source: String) -> String {
    do {
        _ = try decode(type, source)
        return "decoded"
    } catch DecodingError.dataCorrupted(let context) {
        return "corrupted: \(context.debugDescription)"
    } catch DecodingError.typeMismatch(let expected, let context) {
        return "mismatch \(expected): \(context.debugDescription)"
    } catch DecodingError.keyNotFound(let key, _) {
        return "missing \(key.stringValue)"
    } catch {
        return "\(error)"
    }
}
let corrupted = "corrupted: Could not decode a PlaceRepresentation"
check((try? decode(R.self, "\"abcd\"")) == .address("abcd"), "a base64-looking address stays an address")
check(failure(R.self, "{}") == corrupted, "e1")
check(failure(D.SupportingPlaceRepresentation.self, "{}")
    == "mismatch SupportingPlaceRepresentation: Invalid number of keys found, expected one.", "e2")
check(failure(D.self, "{}") == "missing representations", "e3")
check(failure(D.self, "{\"representations\":[]}") == "missing supportingRepresentations", "e4")
check(failure(D.self, "{\"representations\":[],\"supportingRepresentations\":[],\"extra\":1}")
    == "missing internalSupportingRepresentations", "e5")
check(failure(R.self, "{\"address\":\"a\",\"coordinate\":[1,2]}") == corrupted, "e6")

// A device location is a keyed archive. The inner keys come from CoreLocation, so only values are compared.
for (label, decoded) in [
    ("JSON", Result { try JSONDecoder().decode(R.self, from: encoder.encode(R.deviceLocation(a))) }),
    ("plist", Result { try PropertyListDecoder().decode([R].self, from: plist.encode([R.deviceLocation(a)]))[0] }),
] {
    if case .success(.deviceLocation(let b)) = decoded {
        check(b.coordinate.latitude == 1.5 && b.coordinate.longitude == -2.25 && b.altitude == 3
            && b.horizontalAccuracy == 4 && b.verticalAccuracy == 5
            && b.timestamp.timeIntervalSinceReferenceDate == 8, "device location round trip, \(label)")
    } else {
        check(false, "device location round trip, \(label): \(decoded)")
    }
}

print(failures == 0 ? "PASS: \(marker)" : "FAIL: \(marker): \(failures) checks")
exit(failures == 0 ? 0 : 1)
