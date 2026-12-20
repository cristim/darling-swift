// NLEmbedding.vector(for:), NLEmbedding.enumerateNeighbors(for:...) and
// NLContextualEmbeddingResult.enumerateTokenVectors(in:using:) through the NaturalLanguage overlay, under Darling.
// Darling has no embedding data, so an embedding returns nil for a vector and visits no neighbor (documented no-model result).
import Foundation
import NaturalLanguage

// Unbuffered, so a crash still shows the last passing check.
setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "ok:" : "FAIL:", label)
    if !condition { failures += 1 }
}

// The test is linked weakly against libswiftNaturalLanguage, so a build without these members reports FAIL instead of
// failing to launch.
let overlay = [
    "$sSo11NLEmbeddingC15NaturalLanguageE6vector3forSaySdGSgSS_tF",
    "$sSo11NLEmbeddingC15NaturalLanguageE18enumerateNeighbors3for12maximumCount12distanceType5usingySS_SiSo010NLDistanceJ0VSbSS_SdtXEtF",
    "$sSo27NLContextualEmbeddingResultC15NaturalLanguageE21enumerateTokenVectors2in5usingySnySS5IndexVG_SbSaySdG_AItXEtF",
]
for name in overlay {
    check(dlsym(UnsafeMutableRawPointer(bitPattern: -2), name) != nil, "exported \(name)")
}
if failures != 0 {
    print("\(failures) FAILED")
    exit(1)
}

let embedding = NLEmbedding()
check(embedding.vector(for: "swift") == nil, "vector(for:) is nil without embedding data")
check(embedding.vector(for: "") == nil, "vector(for: empty) is nil")

var visited = 0
embedding.enumerateNeighbors(for: "swift", maximumCount: 5) { _, _ in
    visited += 1
    return true
}
check(visited == 0, "enumerateNeighbors(for: String) visits nothing (\(visited))")
check(embedding.neighbors(for: "swift", maximumCount: 5).isEmpty, "neighbors(for: String) is empty")
embedding.enumerateNeighbors(for: [0.0, 1.0], maximumCount: 5) { _, _ in
    visited += 1
    return true
}
check(visited == 0, "enumerateNeighbors(for: [Double]) visits nothing (\(visited))")
check(embedding.neighbors(for: [0.0, 1.0], maximumCount: 5).isEmpty, "neighbors(for: [Double]) is empty")

check(NLEmbedding.wordEmbedding(for: .english) == nil, "wordEmbedding(for:) is nil without embedding data")

check(embedding.distance(between: "a", and: "b") == Double.greatestFiniteMagnitude,
      "distance(between:and:) is the no-model distance")

var writeError: Error?
do {
    try NLEmbedding.write([:], language: nil, revision: 1, to: URL(fileURLWithPath: "/nonexistent/embedding"))
} catch {
    writeError = error
}
check(writeError.map { $0._code } == NSFileWriteUnknownError && writeError.map { $0._domain } == NSCocoaErrorDomain, "write(_:language:revision:to:) throws NSFileWriteUnknownError")

print(failures == 0 ? "natural_language_embedding: ALL PASSED" : "natural_language_embedding: \(failures) FAILED")
