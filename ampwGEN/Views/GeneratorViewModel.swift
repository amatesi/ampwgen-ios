import Foundation
import Observation
import UIKit

@MainActor
@Observable
final class GeneratorViewModel {
    private enum StorageKey {
        static let wordCount = "ampwgen.wordCount"
        static let separator = "ampwgen.separator"
    }

    private let generator: PassphraseGenerator
    private var toastTask: Task<Void, Never>?

    var passphrase: String = ""
    var showCopiedToast: Bool = false

    // Haptic triggers for .sensoryFeedback
    var regenerateTrigger: Int = 0
    var copyTrigger: Int = 0
    var sliderStepTrigger: Int = 0

    var wordCount: Int {
        didSet {
            let clamped = min(max(wordCount, PassphraseGenerator.minWords), PassphraseGenerator.maxWords)
            if wordCount != clamped {
                wordCount = clamped
                return
            }
            if oldValue != wordCount {
                UserDefaults.standard.set(wordCount, forKey: StorageKey.wordCount)
                sliderStepTrigger &+= 1
                regenerate(triggerHaptic: false)
            }
        }
    }

    var separator: SeparatorOption {
        didSet {
            if oldValue != separator {
                UserDefaults.standard.set(separator.rawValue, forKey: StorageKey.separator)
                regenerate(triggerHaptic: false)
            }
        }
    }

    var showMFAWarning: Bool {
        wordCount <= 2
    }

    init(generator: PassphraseGenerator = .shared) {
        self.generator = generator

        let savedWords = UserDefaults.standard.object(forKey: StorageKey.wordCount) as? Int
        self.wordCount = min(
            max(savedWords ?? PassphraseGenerator.defaultWords, PassphraseGenerator.minWords),
            PassphraseGenerator.maxWords
        )

        if let savedSep = UserDefaults.standard.string(forKey: StorageKey.separator),
           let parsed = SeparatorOption(rawValue: savedSep) {
            self.separator = parsed
        } else {
            self.separator = .random
        }

        regenerate(triggerHaptic: false)
    }

    func regenerate(triggerHaptic: Bool = true) {
        if let next = try? generator.generate(wordCount: wordCount, separator: separator) {
            passphrase = next
        }
        if triggerHaptic {
            regenerateTrigger &+= 1
        }
    }

    func copyToClipboard() {
        guard !passphrase.isEmpty else { return }
        ClipboardService.copy(passphrase)
        copyTrigger &+= 1
        showCopiedToast = true
        UIAccessibility.post(notification: .announcement, argument: "Passphrase copied to local clipboard")

        toastTask?.cancel()
        toastTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(1200))
            guard !Task.isCancelled else { return }
            self?.showCopiedToast = false
        }
    }
}
