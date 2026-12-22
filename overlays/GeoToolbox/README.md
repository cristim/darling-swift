# GeoToolbox

`PlaceDescriptor` and its representations, written for Darling from the module interface and `.tbd` of the macOS SDK,
Apple's public documentation and the export names of the macOS library. The coded format, the description, equality
and the accessors are as guest probes G-XM10 to G-XM13 showed them: exported GeoToolbox API called in a Darling guest,
with GeoToolbox loaded from the macOS cache, results only. No Apple binary or private source was read.
`CLLocation` and `CLLocationCoordinate2D` come from Darling's CoreLocation. macOS links GeoToolbox against
`_LocationEssentials` instead, which Darling does not have yet.

## Off by default

`-DDARLING_BUILD_SWIFT_GEOTOOLBOX=ON` builds and installs the framework; with the default `OFF` nothing of it is
built or installed. The reason is that exported names are still missing (below), while a copy on disk takes precedence
over the copy in the macOS cache. `tests/geotoolbox.swift` is compiled by hand against a build with the option on.

## Coded format

- A `PlaceRepresentation` is a single value: an address is a string, a coordinate is `{latitude, longitude}`, a device
  location is `Data` holding a keyed archive of the `CLLocation`.
- A `SupportingPlaceRepresentation` is `{"serviceIdentifiers":{"_0":{...}}}`.
- A `PlaceDescriptor` has `commonName` (left out when nil), `representations`, `supportingRepresentations` and
  `internalSupportingRepresentations`. The last three are always written and required.

The element type of `internalSupportingRepresentations` is unknown (the probes only saw it empty). Decoded elements
are stored as the plain values the decoder gives (null, Boolean, number, string, data, date, array, dictionary) and
written back; nothing reads them, and `==` ignores them. Whether macOS compares them is unknown.

JSON writes `Data` as a base64 string, so a string that decodes to a binary property list is taken as a device
location, and any other as an address.

## Device locations and CoreLocation

The inner content of the archive is whatever CoreLocation's `CLLocation` writes. Coding a device location needs a
`CLLocation` that adopts `NSSecureCoding`; with one that does not, encoding and decoding throw. An older Darling
`CLLocation` is such a stub. The one on the main repository's master writes the
`kCLLocationCodingKey...` names for coordinate, altitude, accuracies, course, speed and timestamp. The archive that the
probe printed has those names and more (speed and course accuracy, floor, source information among them), which
Darling's `CLLocation` does not read. Reading an archive across Darling and macOS is untested in both directions.

`==` compares device locations by object identity, because macOS found two objects with equal values unequal.
Darling's `-[CLLocation isEqual:]` compares values, so it is not used.

## Differences from newer macOS

Apple's documentation of `init(representations:commonName:supportingRepresentations:)` says that from iOS 27 an empty
`representations` array, an empty address or an invalid coordinate crashes. This initializer accepts all three.

## Unknown

- `description` ends in `hasMapKitIdentifier: false`, as for every probed value. What makes it true on macOS is unknown.

## Not implemented

GeoToolbox.tbd of SDK 26.2 lists 63 names; 43 are defined here and 20 are missing. Three more names are defined
here that the .tbd does not list, those of `description` and `CustomStringConvertible`. An image that binds a missing
name strongly fails to load from disk against this library; a weak bind resolves to null instead. What an image in the
macOS cache gets, whose binds the cache builder has already resolved, has not been tested.

- `wellKnownName`, `placeRepresentations`, `supportingPlaceRepresentations`, the failable initializer taking those
  labels, `serviceIdentifierFor(serviceProvider:)` and `_placemarkData` (XM2-14).
- The metadata of a nested class `__`.

Also not defined, and not in the .tbd: `serviceIdentifiers`, the `internal...` members and their initializer,
`init(with:appendingServiceIdentifiers:...)` (XM2-14), `_GeoToolboxVersionNumber` and `_GeoToolboxVersionString`.
