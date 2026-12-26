import IncrementalParsing
import Testing

@Test func byteExactMatchKeepsExistingSnapshotEqualityAndHashing() {
    let composed = SourceSnapshot(text: "\u{e9}", revision: .init(1))
    let decomposed = SourceSnapshot(text: "e\u{301}", revision: .init(1))
    #expect(composed == decomposed)
    #expect(Set([composed, decomposed]).count == 1)
    #expect(!composed.isByteExactMatch(to: decomposed))
    #expect(composed.isByteExactMatch(to: .init(text: composed.text, revision: .init(1))))
    #expect(!composed.isByteExactMatch(to: .init(text: composed.text, revision: .init(2))))
}
