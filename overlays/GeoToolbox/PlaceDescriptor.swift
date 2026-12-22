// SPDX-License-Identifier: Apache-2.0
//
// GeoToolbox's public API, written for Darling from the SDK module interface and Apple's public documentation.
// Coded format, description, equality and accessors are as guest probes G-XM10 to G-XM13 showed them.
// README.md lists what is left out and what is still unknown.

@preconcurrency import Foundation
@preconcurrency @_exported import CoreLocation

public struct PlaceDescriptor: Sendable, Equatable, Codable {
	public enum PlaceRepresentation: Sendable, Equatable, Codable {
		case address(String)
		case coordinate(CLLocationCoordinate2D)
		case deviceLocation(CLLocation)

		public static func == (lhs: PlaceRepresentation, rhs: PlaceRepresentation) -> Bool {
			switch (lhs, rhs) {
			case (.address(let a), .address(let b)):
				return a == b
			case (.coordinate(let a), .coordinate(let b)):
				return a.latitude == b.latitude && a.longitude == b.longitude
			case (.deviceLocation(let a), .deviceLocation(let b)):
				// Not isEqual:, which compares values in Darling; macOS keeps equal-valued objects unequal.
				return a === b
			default:
				return false
			}
		}

		private struct Coordinate: Codable {
			let latitude, longitude: Double
		}

		public init(from decoder: any Decoder) throws {
			let container = try decoder.singleValueContainer()
			// JSON writes Data as a base64 string, so the archive is looked for before the address.
			if let data = try? container.decode(Data.self), data.starts(with: Array("bplist00".utf8)) {
				// A CLLocation without NSCoding must not reach the unarchiver, which would not notice.
				if CLLocation.instancesRespond(to: NSSelectorFromString("initWithCoder:")),
					let location = try NSKeyedUnarchiver.unarchivedObject(ofClass: CLLocation.self, from: data) {
					self = .deviceLocation(location)
					return
				}
			} else if let address = try? container.decode(String.self) {
				self = .address(address)
				return
			} else if let value = try? container.decode(Coordinate.self) {
				self = .coordinate(CLLocationCoordinate2D(latitude: value.latitude, longitude: value.longitude))
				return
			}
			throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath,
				debugDescription: "Could not decode a PlaceRepresentation"))
		}

		public func encode(to encoder: any Encoder) throws {
			var container = encoder.singleValueContainer()
			switch self {
			case .address(let address):
				try container.encode(address)
			case .coordinate(let value):
				try container.encode(Coordinate(latitude: value.latitude, longitude: value.longitude))
			case .deviceLocation(let location):
				// Throws when CoreLocation's CLLocation does not adopt NSSecureCoding.
				try container.encode(NSKeyedArchiver.archivedData(withRootObject: location, requiringSecureCoding: true))
			}
		}
	}

	public enum SupportingPlaceRepresentation: Sendable, Equatable, Codable {
		case serviceIdentifiers([String: String])

		public static func == (lhs: SupportingPlaceRepresentation, rhs: SupportingPlaceRepresentation) -> Bool {
			switch (lhs, rhs) {
			case (.serviceIdentifiers(let a), .serviceIdentifiers(let b)):
				return a == b
			}
		}
	}

	public let commonName: String?
	public let representations: [PlaceRepresentation]
	public let supportingRepresentations: [SupportingPlaceRepresentation]
	// Always coded and required. Its element type is unknown, so decoded elements are only kept to be written
	// back. Whether macOS compares them is unknown; == here does not.
	private let internalSupportingRepresentations: [CodedValue]

	public init(representations: [PlaceRepresentation], commonName: String?,
		supportingRepresentations: [SupportingPlaceRepresentation] = []) {
		self.representations = representations
		self.commonName = commonName
		self.supportingRepresentations = supportingRepresentations
		internalSupportingRepresentations = []
	}

	public static func == (lhs: PlaceDescriptor, rhs: PlaceDescriptor) -> Bool {
		lhs.representations == rhs.representations && lhs.commonName == rhs.commonName
			&& lhs.supportingRepresentations == rhs.supportingRepresentations
	}
}

extension PlaceDescriptor {
	/// An address from the representations.
	public var address: String? {
		for case .address(let address) in representations {
			return address
		}
		return nil
	}

	/// A coordinate from the representations.
	public var coordinate: CLLocationCoordinate2D? {
		for representation in representations {
			switch representation {
			case .coordinate(let coordinate):
				return coordinate
			case .deviceLocation(let location):
				return location.coordinate
			case .address:
				continue
			}
		}
		return nil
	}

	/// The provider's identifier from the supporting representations.
	public func serviceIdentifier(for serviceProvider: String) -> String? {
		for case .serviceIdentifiers(let identifiers) in supportingRepresentations {
			if let identifier = identifiers[serviceProvider] {
				return identifier
			}
		}
		return nil
	}
}

extension PlaceDescriptor: CustomStringConvertible {
	public var description: String {
		// Every probed value had hasMapKitIdentifier false; what makes it true on macOS is unknown.
		"Place descriptor with CommonName: \(String(describing: commonName)) hasAddress: \(address != nil) "
			+ "hasCoordinate: \(coordinate != nil) hasMapKitIdentifier: false"
	}
}

// Any value a decoder can hold.
private enum CodedValue: Sendable, Codable {
	case null, bool(Bool), signed(Int64), unsigned(UInt64), double(Double), string(String), data(Data), date(Date)
	case array([CodedValue]), dictionary([String: CodedValue])

	init(from decoder: any Decoder) throws {
		let container = try decoder.singleValueContainer()
		if container.decodeNil() {
			self = .null
		} else if let value = try? container.decode(Bool.self) {
			self = .bool(value)
		} else if let value = try? container.decode(Int64.self) {
			self = .signed(value)
		} else if let value = try? container.decode(UInt64.self) {
			self = .unsigned(value)
		} else if let value = try? container.decode(Double.self) {
			self = .double(value)
		} else if let value = try? container.decode(String.self) {
			self = .string(value)
		} else if let value = try? container.decode(Data.self) {
			self = .data(value)
		} else if let value = try? container.decode(Date.self) {
			self = .date(value)
		} else if let value = try? container.decode([CodedValue].self) {
			self = .array(value)
		} else {
			self = .dictionary(try container.decode([String: CodedValue].self))
		}
	}

	func encode(to encoder: any Encoder) throws {
		var container = encoder.singleValueContainer()
		switch self {
		case .null: try container.encodeNil()
		case .bool(let value): try container.encode(value)
		case .signed(let value): try container.encode(value)
		case .unsigned(let value): try container.encode(value)
		case .double(let value): try container.encode(value)
		case .string(let value): try container.encode(value)
		case .data(let value): try container.encode(value)
		case .date(let value): try container.encode(value)
		case .array(let value): try container.encode(value)
		case .dictionary(let value): try container.encode(value)
		}
	}
}
