import AppIntents

struct GeneratePassphraseIntent: AppIntent {
    static let title: LocalizedStringResource = "Generate Passphrase"
    static let description = IntentDescription(
        "Generates a memorable, 100% local ampwGEN passphrase and optionally copies it to your local clipboard."
    )
    static let openAppWhenRun: Bool = false

    @Parameter(title: "Words", default: 3, inclusiveRange: (1, 6))
    var wordCount: Int

    @Parameter(title: "Copy to Clipboard", default: true)
    var copyToClipboard: Bool

    func perform() async throws -> some IntentResult & ReturnsValue<String> & ProvidesDialog {
        let passphrase = try PassphraseGenerator.shared.generate(
            wordCount: wordCount,
            separator: .random
        )
        if copyToClipboard {
            await MainActor.run {
                ClipboardService.copy(passphrase)
            }
        }
        let dialog: IntentDialog = copyToClipboard
            ? "Generated a new ampwGEN passphrase and copied it to your local clipboard."
            : "Generated a new ampwGEN passphrase."
        return .result(value: passphrase, dialog: dialog)
    }
}

struct AmpwGenShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: GeneratePassphraseIntent(),
            phrases: [
                "Generate passphrase with \(.applicationName)",
                "New \(.applicationName) passphrase"
            ],
            shortTitle: "Generate Passphrase",
            systemImageName: "key.fill"
        )
    }
}
