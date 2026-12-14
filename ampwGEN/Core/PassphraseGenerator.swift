import Foundation
import Security

public enum PassphraseGeneratorError: Error, LocalizedError, Equatable {
    case wordlistNotFound
    case emptyWordlist
    case randomGenerationFailed(OSStatus)

    public var errorDescription: String? {
        switch self {
        case .wordlistNotFound:
            return "Bundled wordlist.txt was not found."
        case .emptyWordlist:
            return "Wordlist is empty."
        case .randomGenerationFailed(let status):
            return "OS cryptographic RNG failed (OSStatus: \(status))."
        }
    }
}

public protocol RandomBytesProvider: Sendable {
    func nextUInt32() throws -> UInt32
}

public struct SystemRandomBytesProvider: RandomBytesProvider {
    public init() {}

    public func nextUInt32() throws -> UInt32 {
        var value: UInt32 = 0
        let status = SecRandomCopyBytes(kSecRandomDefault, MemoryLayout<UInt32>.size, &value)
        guard status == errSecSuccess else {
            throw PassphraseGeneratorError.randomGenerationFailed(status)
        }
        return value
    }
}

public enum SeparatorOption: String, CaseIterable, Identifiable, Sendable, Codable {
    case random = "random"
    case dash = "-"
    case equals = "="
    case at = "@"
    case hash = "#"
    case dollar = "$"
    case underscore = "_"
    case colon = ":"
    case comma = ","

    public static let fixedSeparators: [String] = ["-", "=", "@", "#", "$", "_", ":", ","]
    public static let fallbackSeparator: String = "-"

    public var id: String { rawValue }

    public var displayLabel: String {
        switch self {
        case .random:
            return "Random (- = @ # $ _ : ,)"
        default:
            return rawValue
        }
    }
}

public struct PassphraseGenerator: Sendable {
    public static let minWords = 1
    public static let maxWords = 6
    public static let defaultWords = 3
    public static let expectedWordlistCount = 7_776
    public static let trailingSymbolPool: [Character] = Array("!#%+@:=?*")
    public static let trailingSymbolCount = 3

    public let words: [String]
    private let rng: any RandomBytesProvider

    public static let shared: PassphraseGenerator = {
        do {
            return try PassphraseGenerator(bundle: .main)
        } catch {
            fatalError("Failed to initialize PassphraseGenerator: \(error.localizedDescription)")
        }
    }()

    public init(words: [String], rng: any RandomBytesProvider = SystemRandomBytesProvider()) throws {
        let cleaned = words
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        guard !cleaned.isEmpty else {
            throw PassphraseGeneratorError.emptyWordlist
        }
        self.words = cleaned
        self.rng = rng
    }

    public init(bundle: Bundle = .main, rng: any RandomBytesProvider = SystemRandomBytesProvider()) throws {
        guard let url = bundle.url(forResource: "wordlist", withExtension: "txt") else {
            throw PassphraseGeneratorError.wordlistNotFound
        }
        let content = try String(contentsOf: url, encoding: .utf8)
        let lines = content.components(separatedBy: .newlines)
        try self.init(words: lines, rng: rng)
    }

    public func generate(
        wordCount: Int = PassphraseGenerator.defaultWords,
        separator: SeparatorOption = .random
    ) throws -> String {
        let clampedCount = min(max(wordCount, Self.minWords), Self.maxWords)

        var selectedWords: [String] = []
        selectedWords.reserveCapacity(clampedCount)
        for _ in 0..<clampedCount {
            let index = try uniformRandom(upperBound: words.count)
            selectedWords.append(Self.capitalizeWord(words[index]))
        }

        var output = ""
        for (i, word) in selectedWords.enumerated() {
            output.append(word)
            if i < selectedWords.count - 1 {
                output.append(try resolveSeparator(separator))
            }
        }

        let fourDigitNumber = 1000 + (try uniformRandom(upperBound: 9000))
        output.append(String(fourDigitNumber))

        for _ in 0..<Self.trailingSymbolCount {
            let symbolIndex = try uniformRandom(upperBound: Self.trailingSymbolPool.count)
            output.append(Self.trailingSymbolPool[symbolIndex])
        }

        return output
    }

    /// Rejection-sampled uniform random integer in `0..<upperBound` (zero modulo bias).
    public func uniformRandom(upperBound: Int) throws -> Int {
        precondition(upperBound > 0, "upperBound must be positive")
        let bound = UInt32(upperBound)
        let threshold = (0 &- bound) % bound
        while true {
            let candidate = try rng.nextUInt32()
            if candidate >= threshold {
                return Int(candidate % bound)
            }
        }
    }

    public static func capitalizeWord(_ word: String) -> String {
        guard let first = word.first else { return "" }
        return first.uppercased() + word.dropFirst()
    }

    private func resolveSeparator(_ option: SeparatorOption) throws -> String {
        switch option {
        case .random:
            let pool = SeparatorOption.fixedSeparators
            guard !pool.isEmpty else { return SeparatorOption.fallbackSeparator }
            let index = try uniformRandom(upperBound: pool.count)
            return pool[index]
        default:
            return option.rawValue
        }
    }
}
