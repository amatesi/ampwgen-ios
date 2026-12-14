import Foundation
import UIKit
import UniformTypeIdentifiers

public enum ClipboardService {
    /// Copies the passphrase to the local-only pasteboard (no Universal Clipboard / Handoff sync)
    /// and automatically expires it after `expirationSeconds` (default: 120 seconds).
    @MainActor
    public static func copy(_ passphrase: String, expirationSeconds: TimeInterval = 120) {
        let item: [String: Any] = [
            UTType.utf8PlainText.identifier: passphrase
        ]
        let options: [UIPasteboard.OptionsKey: Any] = [
            .localOnly: true,
            .expirationDate: Date().addingTimeInterval(expirationSeconds)
        ]
        UIPasteboard.general.setItems([item], options: options)
    }
}
