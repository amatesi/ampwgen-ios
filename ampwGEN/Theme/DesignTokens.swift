import SwiftUI

enum DesignTokens {
    // Canvas gradient
    static let bgLight = Color(red: 215 / 255, green: 240 / 255, blue: 178 / 255)
    static let bgDeep = Color(red: 0 / 255, green: 153 / 255, blue: 51 / 255)

    // Frosted surfaces & borders
    static let surface = Color(red: 8 / 255, green: 36 / 255, blue: 18 / 255, opacity: 0.44)
    static let surfaceStrong = Color(red: 6 / 255, green: 26 / 255, blue: 13 / 255, opacity: 0.56)
    static let borderSubtle = Color.white.opacity(0.24)
    static let borderStrong = Color.white.opacity(0.42)

    // Typography
    static let textPrimary = Color.white
    static let textMuted = Color.white.opacity(0.86)

    // Accents
    static let accent = Color(red: 204 / 255, green: 69 / 255, blue: 161 / 255)
    static let accentBorder = Color(red: 223 / 255, green: 105 / 255, blue: 186 / 255)
    static let accentSoft = Color(red: 224 / 255, green: 143 / 255, blue: 199 / 255)
    static let accentActive = Color(red: 168 / 255, green: 18 / 255, blue: 122 / 255)
    static let toastYellow = Color(red: 255 / 255, green: 247 / 255, blue: 153 / 255)

    // MFA warning
    static let warnBg = Color(red: 120 / 255, green: 20 / 255, blue: 20 / 255, opacity: 0.65)
    static let warnBorder = Color(red: 255 / 255, green: 220 / 255, blue: 120 / 255, opacity: 0.70)
}

struct CanvasBackground: View {
    var body: some View {
        GeometryReader { geo in
            let radius = max(geo.size.width, geo.size.height) * 1.15
            ZStack {
                DesignTokens.bgDeep
                RadialGradient(
                    stops: [
                        .init(color: DesignTokens.bgLight, location: 0.0),
                        .init(color: DesignTokens.bgLight, location: 0.25),
                        .init(color: DesignTokens.bgDeep, location: 1.0)
                    ],
                    center: .bottomTrailing,
                    startRadius: 10,
                    endRadius: radius
                )
            }
            .ignoresSafeArea()
        }
    }
}

struct AmpwButtonStyle: ButtonStyle {
    let fill: Color
    let border: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .foregroundStyle(DesignTokens.textPrimary)
            .frame(maxWidth: .infinity, minHeight: 52)
            .padding(.horizontal, 14)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(configuration.isPressed ? DesignTokens.accentActive : fill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(border, lineWidth: 1.5)
            )
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.98 : 1.0)
            .animation(
                reduceMotion ? nil : .easeOut(duration: 0.16),
                value: configuration.isPressed
            )
    }
}
