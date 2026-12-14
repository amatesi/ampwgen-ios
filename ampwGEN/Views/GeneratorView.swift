import SwiftUI

struct GeneratorView: View {
    @State private var viewModel = GeneratorViewModel()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            CanvasBackground()

            ScrollView {
                VStack(spacing: 20) {
                    Image("AmpwGenLogo")
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 46)
                        .accessibilityLabel("ampwGEN")
                        .padding(.top, 8)

                    VStack(spacing: 18) {
                        passphraseReadout
                        actionButtons
                        WordsSliderView(value: $viewModel.wordCount)

                        if viewModel.showMFAWarning {
                            mfaWarningBanner
                                .transition(reduceMotion ? .opacity : .opacity.combined(with: .move(edge: .top)))
                        }

                        separatorPicker
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(.ultraThinMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(DesignTokens.surface)
                            )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(DesignTokens.borderSubtle, lineWidth: 1)
                    )
                    .animation(reduceMotion ? nil : .easeOut(duration: 0.16), value: viewModel.showMFAWarning)

                    Text("100% offline • Zero tracking • Local clipboard")
                        .font(.footnote)
                        .foregroundStyle(DesignTokens.textMuted)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(DesignTokens.surfaceStrong)
                        )
                }
                .frame(maxWidth: 520)
                .padding(.horizontal, 20)
                .padding(.vertical, 24)
                .frame(maxWidth: .infinity)
            }
        }
        .preferredColorScheme(.dark)
        .sensoryFeedback(.impact(weight: .medium), trigger: viewModel.regenerateTrigger)
        .sensoryFeedback(.success, trigger: viewModel.copyTrigger)
        .sensoryFeedback(.selection, trigger: viewModel.sliderStepTrigger)
    }

    private var passphraseReadout: some View {
        VStack(spacing: 8) {
            Text(viewModel.passphrase)
                .font(.system(.title3, design: .monospaced).weight(.bold))
                .foregroundStyle(DesignTokens.textPrimary)
                .multilineTextAlignment(.center)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, minHeight: 68)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(DesignTokens.surfaceStrong)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(DesignTokens.borderStrong, lineWidth: 1)
                )
                .contentShape(Rectangle())
                .onTapGesture {
                    viewModel.copyToClipboard()
                }
                .accessibilityLabel("Generated passphrase")
                .accessibilityValue(viewModel.passphrase)
                .accessibilityHint("Double tap to copy passphrase to local clipboard")

            Text(viewModel.showCopiedToast ? "Copied to local clipboard" : " ")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(DesignTokens.toastYellow)
                .opacity(viewModel.showCopiedToast ? 1 : 0)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.16), value: viewModel.showCopiedToast)
                .accessibilityHidden(!viewModel.showCopiedToast)
        }
    }

    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button {
                viewModel.regenerate()
            } label: {
                Label("New passphrase", systemImage: "plus")
            }
            .buttonStyle(AmpwButtonStyle(fill: DesignTokens.accent, border: DesignTokens.accentBorder))
            .keyboardShortcut("n", modifiers: .command)

            Button {
                viewModel.copyToClipboard()
            } label: {
                Label("Copy", systemImage: "doc.on.doc")
            }
            .buttonStyle(AmpwButtonStyle(fill: DesignTokens.accentSoft, border: DesignTokens.accent))
            .keyboardShortcut("c", modifiers: .command)
        }
    }

    private var mfaWarningBanner: some View {
        Text("Short passphrase (1 to 2 words): fine for low-risk or MFA/passkey-protected accounts, not ideal standalone for high-value logins.")
            .font(.subheadline)
            .foregroundStyle(DesignTokens.textPrimary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(DesignTokens.warnBg)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(DesignTokens.warnBorder, lineWidth: 1)
            )
    }

    private var separatorPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Separator")
                .font(.body.weight(.semibold))
                .foregroundStyle(DesignTokens.textPrimary)

            Menu {
                ForEach(SeparatorOption.allCases) { option in
                    Button {
                        viewModel.separator = option
                    } label: {
                        if option == viewModel.separator {
                            Label(option.displayLabel, systemImage: "checkmark")
                        } else {
                            Text(option.displayLabel)
                        }
                    }
                }
            } label: {
                HStack {
                    Text(viewModel.separator.displayLabel)
                        .font(.system(.body, design: .monospaced).weight(.medium))
                        .foregroundStyle(DesignTokens.textPrimary)
                        .lineLimit(1)
                    Spacer()
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(DesignTokens.textMuted)
                }
                .frame(maxWidth: .infinity, minHeight: 48)
                .padding(.horizontal, 14)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(DesignTokens.surfaceStrong)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(DesignTokens.borderStrong, lineWidth: 1)
                )
            }
            .accessibilityLabel("Separator")
            .accessibilityValue(viewModel.separator.displayLabel)
        }
    }
}
