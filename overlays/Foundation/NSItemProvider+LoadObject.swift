// Written for Darling from the public Foundation interface (NSItemProvider.loadObject(ofClass:completionHandler:)).

@_exported import Foundation // Clang module

@available(macOS 10.13, iOS 11.0, watchOS 4.0, tvOS 11.0, *)
extension NSItemProvider {
    /// Bridges to -loadObjectOfClass:completionHandler: with the class of T's Objective-C type, then bridges the
    /// loaded object back to T.
    @preconcurrency
    public func loadObject<T>(
        ofClass: T.Type,
        completionHandler: @escaping @Sendable (T?, (any Error)?) -> Void
    ) -> Progress where T: _ObjectiveCBridgeable, T._ObjectiveCType: NSItemProviderReading {
        let objcClass: any NSItemProviderReading.Type = T._ObjectiveCType.self
        return loadObject(ofClass: objcClass) { object, error in
            guard let object else {
                completionHandler(nil, error)
                return
            }
            guard let bridged = object as? T._ObjectiveCType else {
                completionHandler(nil, NSError(domain: NSItemProviderErrorDomain,
                                               code: NSItemProviderErrorCode.unexpectedValueClassError.rawValue,
                                               userInfo: nil))
                return
            }
            completionHandler(T._unconditionallyBridgeFromObjectiveC(bridged), nil)
        }
    }
}
