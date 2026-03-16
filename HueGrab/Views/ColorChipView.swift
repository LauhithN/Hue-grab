import SwiftUI

struct ColorChipView: View {
    let color: PaletteColor
    let recommendedPair: ReadablePair?
    let isCopied: Bool
    let index: Int
    let animationSeed: Int
    let onCopy: () -> Void
    let onDetails: () -> Void

    @State private var isVisible = false

    private var swatchLabel: String {
        if color.saturation < 0.18 {
            return "Neutral"
        }

        return color.luminance < 0.34 ? "Deep accent" : "Accent"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.medium) {
            swatchPreview

            VStack(alignment: .leading, spacing: 6) {
                Text(color.hex)
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .foregroundStyle(AppTheme.Colors.ink)

                Text("RGB \(color.rgbDisplayValue)")
                    .font(.system(.footnote, design: .rounded).weight(.medium))
                    .foregroundStyle(AppTheme.Colors.inkMuted)

                if let recommendedPair {
                    Label("Best text: \(recommendedPair.foreground.hex)", systemImage: "textformat")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.Colors.inkSoft)
                }
            }

            HStack(spacing: AppTheme.Spacing.xSmall) {
                Button(action: onCopy) {
                    Label(isCopied ? "Copied" : "Copy HEX", systemImage: isCopied ? "checkmark.circle.fill" : "doc.on.doc")
                        .font(.system(.footnote, design: .rounded).weight(.bold))
                        .foregroundStyle(AppTheme.Colors.ink)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color.white.opacity(0.72))
                        )
                }
                .buttonStyle(StudioPressableButtonStyle(scale: 0.97))
                .accessibilityLabel("Copy \(color.hex)")

                Button(action: onDetails) {
                    Image(systemName: "info.circle.fill")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(AppTheme.Colors.ink)
                        .frame(width: 48, height: 48)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color.white.opacity(0.72))
                        )
                }
                .buttonStyle(StudioPressableButtonStyle(scale: 0.97))
                .accessibilityLabel("Open color details for \(color.hex)")
            }
        }
        .padding(AppTheme.Spacing.medium)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.Radius.card, style: .continuous)
                .fill(AppTheme.Gradients.cardSurface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.card, style: .continuous)
                .strokeBorder(Color.white.opacity(0.76))
        )
        .shadow(
            color: Color.black.opacity(0.08),
            radius: AppTheme.Shadow.lightRadius,
            x: 0,
            y: AppTheme.Shadow.lightY
        )
        .opacity(isVisible ? 1 : 0)
        .offset(y: isVisible ? 0 : 14)
        .scaleEffect(isVisible ? 1 : 0.975)
        .task(id: animationSeed) {
            isVisible = false
            withAnimation(AppTheme.Motion.cardSpring.delay(Double(index) * 0.06)) {
                isVisible = true
            }
        }
    }

    private var swatchPreview: some View {
        RoundedRectangle(cornerRadius: AppTheme.Radius.medium, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        color.adjustedBrightness(0.08).color,
                        color.color,
                        color.adjustedBrightness(-0.08).color
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(height: 128)
            .overlay(alignment: .topLeading) {
                Text(swatchLabel)
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(overlayTextColor)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(Color.black.opacity(0.16), in: Capsule(style: .continuous))
                    .padding(12)
            }
            .overlay(alignment: .bottomTrailing) {
                if let recommendedPair {
                    VStack(alignment: .trailing, spacing: 3) {
                        Text("Aa")
                            .font(.system(size: 26, weight: .heavy, design: .rounded))
                        Text(recommendedPair.foreground.hex)
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                    }
                    .foregroundStyle(recommendedPair.foreground.color)
                    .padding(12)
                }
            }
            .overlay(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.white.opacity(0.22))
                    .frame(width: 52, height: 12)
                    .padding(12)
            }
    }

    private var overlayTextColor: Color {
        color.luminance > 0.58 ? AppTheme.Colors.ink : Color.white.opacity(0.96)
    }
}

#Preview("Color Chip") {
    ColorChipView(
        color: PaletteColor(red: 0.2, green: 0.55, blue: 0.84),
        recommendedPair: ReadablePair(
            background: PaletteColor(red: 0.2, green: 0.55, blue: 0.84),
            foreground: .white,
            contrastRatio: 5.6,
            passesWCAG: true
        ),
        isCopied: true,
        index: 0,
        animationSeed: 1,
        onCopy: {},
        onDetails: {}
    )
    .padding()
}
