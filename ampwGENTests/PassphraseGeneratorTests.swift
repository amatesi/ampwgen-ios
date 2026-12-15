import XCTest
@testable import ampwGEN

final class PassphraseGeneratorTests: XCTestCase {
    private var generator: PassphraseGenerator!

    override func setUpWithError() throws {
        let bundle = Bundle(for: BundleMarker.self)
        if bundle.url(forResource: "wordlist", withExtension: "txt") != nil {
            generator = try PassphraseGenerator(bundle: bundle)
        } else {
            generator = try PassphraseGenerator(bundle: .main)
        }
    }

    func testBundledWordlistHas7776UniqueWords() {
        XCTAssertEqual(generator.words.count, PassphraseGenerator.expectedWordlistCount)
        XCTAssertEqual(Set(generator.words).count, PassphraseGenerator.expectedWordlistCount)
    }

    func testWordCountClamping() throws {
        let low = try generator.generate(wordCount: 0, separator: .equals)
        let one = try generator.generate(wordCount: 1, separator: .equals)
        XCTAssertFalse(low.dropLast(7).contains("="))
        XCTAssertFalse(one.dropLast(7).contains("="))

        let high = try generator.generate(wordCount: 99, separator: .equals)
        let sepCount = high.dropLast(7).filter { $0 == "=" }.count
        XCTAssertEqual(sepCount, 5)
    }

    func testAllFixedSeparators() throws {
        for option in SeparatorOption.allCases where option != .random {
            let result = try generator.generate(wordCount: 4, separator: option)
            let wordPart = String(result.dropLast(7))
            let sepChar = Character(option.rawValue)
            if option == .dash {
                XCTAssertGreaterThanOrEqual(
                    wordPart.filter { $0 == sepChar }.count,
                    3,
                    "Expected at least 3 '-' in \(wordPart)"
                )
            } else {
                XCTAssertEqual(
                    wordPart.filter { $0 == sepChar }.count,
                    3,
                    "Expected 3 occurrences of \(option.rawValue) in \(wordPart)"
                )
            }
        }
    }

    func testFormatAndRandomnessAcross1200Samples() throws {
        let pattern = #"^[A-Z][a-z-]+([-=@#\$_:,][A-Z][a-z-]+){0,5}[1-9][0-9]{3}[!#%+@:=?*]{3}$"#
        let regex = try NSRegularExpression(pattern: pattern)
        var uniqueSamples = Set<String>()
        uniqueSamples.reserveCapacity(1200)

        for wordCount in 1...6 {
            for _ in 0..<200 {
                let passphrase = try generator.generate(wordCount: wordCount, separator: .random)
                let range = NSRange(passphrase.startIndex..., in: passphrase)
                XCTAssertNotNil(
                    regex.firstMatch(in: passphrase, range: range),
                    "Invalid format for \(wordCount) words: \(passphrase)"
                )
                uniqueSamples.insert(passphrase)
            }
        }

        XCTAssertGreaterThan(uniqueSamples.count, 1190)
    }
}

private final class BundleMarker {}
