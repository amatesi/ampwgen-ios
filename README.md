# 🔐 ampwGEN for iOS

**Memorable, hand-typeable passphrases — generated 100% locally on your iPhone and iPad.**

Native iOS & iPadOS SwiftUI app (`com.ampwgen.ios`) with 1:1 feature and design parity with the [ampwGEN](https://ampwgen.pwrusr.com) web generator, browser extensions, and Android app.

---

## 📱 Download & Install (End-Users)

- **Apple App Store:** *Planned (Phase 2 — paid upfront to cover Apple Developer fees while keeping the binary 100% offline)*
- **Unsigned `.ipa` Sideload (Phase 1):** Download `ampwgen-ios-unsigned.ipa` from the [**GitHub Releases**](../../releases) page and self-sign with AltStore, SideStore, or Sideloadly.
- **Web, Browser Extensions & Android:** Visit [ampwgen.pwrusr.com](https://ampwgen.pwrusr.com).

---

## ✨ Highlights (`v1.0.0`)

- 🔒 **Zero Data Collected, 100% Offline:** Zero network calls, zero third-party SDKs, zero analytics, zero telemetry, and zero privacy-sensitive `Info.plist` permissions.
- 🎲 **Cryptographic Randomness:** Uses Apple's `SecRandomCopyBytes` CSPRNG with rejection sampling (zero modulo bias) and a bundled **7,776-word** EFF-style dictionary.
- ⚡ **Instant Launch:** Generates a ready-to-use passphrase the moment you open the app, with one-tap regeneration and copy.
- 🛡️ **Privacy-Hardened Clipboard:** Copies passphrases with `localOnly: true` (blocks Handoff / Universal Clipboard sync to other devices) and a **120-second auto-expiration**.
- 🎛️ **Customizable:** Choose **1–6 words** (with inline MFA guidance for 1–2 words) and a **random or fixed separator** (`- = @ # $ _ : ,`), paired with a 4-digit number (`1000–9999`) and 3 easy-to-type trailing symbols.
- 🎙️ **Native iOS 17+ Polish:** Universal iPhone & iPad layout, iPad Split View & hardware keyboard shortcuts (`Cmd+N` / `Cmd+C`), tactile haptics (`.sensoryFeedback`), Reduce Motion & VoiceOver support, and built-in **Siri / Shortcuts / Action Button** integration via `AppIntents`.

---

## 🛠️ Building from Source (Developers)

### Prerequisites
- macOS with Xcode 15+ (iOS 17.0+ SDK) and [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)
- *(No local Mac? Push to GitHub to build, test, and package automatically via GitHub Actions `macos-latest` runners.)*

### Commands
```bash
# Generate the Xcode project from project.yml
xcodegen generate

# Run unit tests on the iOS Simulator (verifies 7,776-word list, bounds, separators & 1,200+ samples)
xcodebuild test \
  -project ampwGEN.xcodeproj \
  -scheme ampwGEN \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

---

## ☕ Support & Links

- 🌐 Website: [ampwgen.pwrusr.com](https://ampwgen.pwrusr.com)
- 💻 Source Code: [github.com/amatesi](https://github.com/amatesi)
- ☕ Support Development: [ko-fi.com/amatesi](https://ko-fi.com/amatesi)

---

## 📄 License

Apache-2.0 — see [LICENSE.txt](LICENSE.txt).
