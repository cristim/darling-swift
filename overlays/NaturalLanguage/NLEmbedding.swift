// Copyright (C) 2026 Darling developers
//
// Swift members of NLEmbedding declared by the public NaturalLanguage Swift interface, over the
// NS_REFINED_FOR_SWIFT Objective-C methods of Darling's NaturalLanguage framework. Darling ships no embedding
// data, so no NLEmbedding instance holds a vocabulary: vector(for:) is nil and the neighbor enumerations visit
// nothing. That is the documented result for a string that is not in the embedding.

import Foundation
@_exported import NaturalLanguage

@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension NLEmbedding {
    @nonobjc
    public func distance(
        between firstString: String,
        and secondString: String,
        distanceType: NLDistanceType = .cosine
    ) -> NLDistance {
        return __distanceBetweenString(firstString, andString: secondString, distanceType: distanceType)
    }

    @nonobjc
    public func enumerateNeighbors(
        for string: String,
        maximumCount maxCount: Int,
        distanceType: NLDistanceType = .cosine,
        using block: (String, NLDistance) -> Bool
    ) {
        __enumerateNeighbors(for: string, maximumCount: maxCount, distanceType: distanceType) { neighbor, distance, stop in
            if !block(neighbor, distance) {
                stop.pointee = true
            }
        }
    }

    @nonobjc
    public func neighbors(
        for string: String,
        maximumCount maxCount: Int,
        distanceType: NLDistanceType = .cosine
    ) -> [(String, NLDistance)] {
        var result: [(String, NLDistance)] = []
        enumerateNeighbors(for: string, maximumCount: maxCount, distanceType: distanceType) { neighbor, distance in
            result.append((neighbor, distance))
            return true
        }
        return result
    }

    @nonobjc
    public func enumerateNeighbors(
        for vector: [Double],
        maximumCount maxCount: Int,
        distanceType: NLDistanceType = .cosine,
        using block: (String, NLDistance) -> Bool
    ) {
        __enumerateNeighbors(
            forVector: vector.map { NSNumber(value: $0) }, maximumCount: maxCount, distanceType: distanceType
        ) { neighbor, distance, stop in
            if !block(neighbor, distance) {
                stop.pointee = true
            }
        }
    }

    @nonobjc
    public func neighbors(
        for vector: [Double],
        maximumCount maxCount: Int,
        distanceType: NLDistanceType = .cosine
    ) -> [(String, NLDistance)] {
        var result: [(String, NLDistance)] = []
        enumerateNeighbors(for: vector, maximumCount: maxCount, distanceType: distanceType) { neighbor, distance in
            result.append((neighbor, distance))
            return true
        }
        return result
    }

    @nonobjc
    public func vector(for string: String) -> [Double]? {
        return __vector(for: string)?.map { $0.doubleValue }
    }

    @nonobjc
    public class func write(
        _ dictionary: [String: [Double]],
        language: NLLanguage?,
        revision: Int,
        to url: URL
    ) throws {
        try __write(
            for: dictionary.mapValues { $0.map { NSNumber(value: $0) } },
            language: language,
            revision: revision,
            to: url)
    }
}
