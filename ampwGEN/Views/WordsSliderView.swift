import SwiftUI

struct WordsSliderView: View {
    @Binding var value: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isDragging = false

    private let minVal = PassphraseGenerator.minWords
    private let maxVal = PassphraseGenerator.maxWords
    private let thumbSize: CGFloat = 28

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text("Words")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(DesignTokens.textPrimary)
                Spacer()
                Text("\(value)")
                    .font(.title2.weight(.bold).monospacedDigit())
                    .foregroundStyle(DesignTokens.toastYellow)
                    .contentTransition(reduceMotion ? .identity : .numericText())
            }

            GeometryReader { geo in
                let trackWidth = max(geo.size.width - thumbSize, 1)
                let fraction = CGFloat(value - minVal) / CGFloat(maxVal - minVal)
                let thumbCenterX = (thumbSize / 2) + fraction * trackWidth

                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.28))
                        .frame(height: 10)

                    Capsule()
                        .fill(DesignTokens.accent)
                        .frame(width: max(thumbCenterX, 10), height: 10)

                    Circle()
                        .fill(isDragging ? DesignTokens.accentActive : DesignTokens.accent)
                        .frame(width: thumbSize, height: thumbSize)
                        .overlay(
                            Circle()
                                .strokeBorder(Color.white, lineWidth: 3)
                        )
                        .shadow(color: .black.opacity(0.30), radius: 4, y: 2)
                        .scaleEffect(isDragging && !reduceMotion ? 1.1 : 1.0)
                        .position(x: thumbCenterX, y: geo.size.height / 2)
                        .animation(reduceMotion ? nil : .easeOut(duration: 0.14), value: isDragging)
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { gesture in
                            isDragging = true
                            let clampedX = min(max(gesture.location.x - thumbSize / 2, 0), trackWidth)
                            let step = Int(round((clampedX / trackWidth) * CGFloat(maxVal - minVal))) + minVal
                            if step != value {
                                value = step
                            }
                        }
                        .onEnded { _ in
                            isDragging = false
                        }
                )
            }
            .frame(height: 36)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Word count")
            .accessibilityValue("\(value) words")
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment:
                    if value < maxVal { value += 1 }
                case .decrement:
                    if value > minVal { value -= 1 }
                @unknown default:
                    break
                }
            }

            HStack {
                ForEach(minVal...maxVal, id: \.self) { tick in
                    Button {
                        value = tick
                    } label: {
                        Text("\(tick)")
                            .font(.subheadline.weight(tick == value ? .bold : .medium).monospacedDigit())
                            .foregroundStyle(tick == value ? DesignTokens.toastYellow : DesignTokens.textMuted)
                            .frame(minWidth: 28, minHeight: 28)
                    }
                    .buttonStyle(.plain)
                    if tick < maxVal {
                        Spacer()
                    }
                }
            }
        }
    }
}
