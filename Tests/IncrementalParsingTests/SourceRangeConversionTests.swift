import Foundation
import IncrementalParsing
import Testing

@Test func recoveryRangesPreserveValidBoundariesAndRejectSplitCharacters() {
    let source = "a😀e\u{301}\r\nz"
    for lower in 0...source.utf16.count {
        for upper in lower...source.utf16.count {
            let range = SourceRange(lower, upper)
            let legacyPascal = Range(NSRange(location: lower, length: upper - lower), in: source)
            #expect(range.stringRange(in: source, boundaryPolicy: .foundation) == legacyPascal)
        }
    }
    for offset in [2, 4, 6] {
        #expect(SourceRange(offset, offset).stringRange(in: source) == nil)
    }
    #expect(SourceRange(1, 3).stringRange(in: source).map { String(source[$0]) } == "😀")
    #expect(SourceRange(8, 8).stringRange(in: source) == source.endIndex..<source.endIndex)
    #expect(SourceRange(9, 9).stringRange(in: source) == nil)
}
