import SwiftUI

struct ColorDetailSheetView: View {
    let color: PaletteColor
    let recommendedPair: ReadablePair
    let onCopyHex: () -> Void
    let onCopyRGB: () -> Void

    @Environment(\.dismiss) private var dismiss

    private var blackRatio: Double {
        color.uiColor.contrastRatio(with: UIColor.black)
    }

    private var whiteRatio: Double {
        color.uiColor.contrastRatio(with: UIColor.white)
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: AppTheme.Spacing.xLarge) {
                    heroCard

                    StudioCard {
                        StudioSectionHeader(
                            eyebrow: "Copy",
                            title: "Grab the exact values",
                            subtitle: "Use the format that matches your workflow and keep the result moving."
                        )

                        ViewThatFits(in: .horizontal) {
                            HStack(spacing: AppTheme.Spacing.small) {
                                copyButton(title: "Copy HEX", systemImage: "doc.on.doc", action: onCopyHex)
                                copyButton(title: "Copy RGB", systemImage: "slider.horizontal.3", action: onCopyRGB)
                            }

                            VStack(spacing: AppTheme.Spacing.small) {
                                copyButton(title: "Copy HEX", systemImage: "doc.on.doc", action: onCopyHex)
                                copyButton(title: "Copy RGB", systemImage: "slider.horizontal.3", action: onCopyRGB)
                            }
                        }
                    }

                    StudioCard {
                        StudioSectionHeader(
                            eyebrow: "Readability",
                            title: "Text preview on this swatch",
                            subtitle: "Hue Grab compares the recommended text option with pure black and white so you can judge usability quickly."
                        )

                        VStack(spacing: AppTheme.Spacing.small) {
                            previewCard(
                                title: "Recommended",
                                foreground: recommendedPair.foreground.color,
                                ratio: recommendedPair.contrastDisplayValue,
                                isPassing: recommendedPair.passesWCAG
                            )

                            previewCard(
                                title: "Black text",
                                foreground: Color.black,
                                ratio: String(format: "%.1f:1", blackRatio),
                                isPassing: blackRatio >= AppConstants.Contrast.passThreshold
                            )

                            previewCard(
                                title: "White text",
                                foreground: Color.white,
                                ratio: String(format: "%.1f:1", whiteRatio),
                                isPassing: whiteRatio >= AppConstants.Contrast.passThreshold
                            )
                        }
                    }
                }
                .padding(AppTheme.Spacing.large)
            }
            .background(detailBackground.ignoresSafeArea())
            .navigationTitle("Color Detail")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private var heroCard: some View {
        StudioCard {
            RoundedRectangle(cornerRadius: AppTheme.Radius.hero, style: .continuous)
                .fill(color.color)
                .frame(height: 250)
                .overlay(alignment: .topLeading) {
                    StudioBadge(
                        title: recommendedPair.passesWCAG ? "Contrast-safe" : "Large text only",
                        systemImage: recommendedPair.passesWCAG ? "checkmark.seal.fill" : "exclamationmark.circle.fill",
                        tint: recommendedPair.passesWCAG ? AppTheme.Colors.success : AppTheme.Colors.failure
                    )
                    .padding(AppTheme.Spacing.medium)
                }
                .overlay(alignment: .bottomTrailing) {
                    VStack(alignment: .trailing, spacing: 6) {
                        Text("Aa")
                            .font(.system(size: 42, weight: .heavy, design: .rounded))
                        Text(recommendedPair.foreground.hex)
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                    }
                    .foregroundStyle(recommendedPair.foreground.color)
                    .padding(AppTheme.Spacing.medium)
                }

            VStack(alignment: .leading, spacing: AppTheme.Spacing.xSmall) {
                Text(color.hex)
                    .font(.system(size: 38, weight: .bold, design: .rounded))
                    .fontWidth(.compressed)
                    .foregroundStyle(AppTheme.Colors.ink)

                Text("RGB \(color.rgbDisplayValue)")
                    .font(.system(.title3, design: .rounded).weight(.medium))
                    .foregroundStyle(AppTheme.Colors.inkMuted)

                Text("Recommended text \(recommendedPair.foreground.hex) at \(recommendedPair.contrastDisplayValue).")
                    .font(.system(.footnote, design: .rounded).weight(.semibold))
                    .foregroundStyle(AppTheme.Colors.inkSoft)
            }
        }
    }

    private func copyButton(title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            StudioActionTileLabel(
                title: title,
                subtitle: title == "Copy HEX" ? "Great for design systems and CSS." : "Useful for quick handoff and inspection.",
                systemImage: systemImage,
                emphasis: .secondary,
                isEnabled: true
            )
        }
        .buttonStyle(StudioPressableButtonStyle())
    }

    private func previewCard(title: String, foreground: Color, ratio: String, isPassing: Bool) -> some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
            HStack {
                Text(title)
                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                Spacer()
                Text(ratio)
                    .font(.system(.subheadline, design: .rounded).weight(.bold))
            }
            .foregroundStyle(AppTheme.Colors.ink)

            RoundedRectangle(cornerRadius: AppTheme.Radius.medium, style: .continuous)
                .fill(color.color)
                .frame(height: 110)
                .overlay(alignment: .bottomLeading) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Hue Grab")
                            .font(.system(.headline, design: .rounded).weight(.bold))
                        Text(isPassing ? "Comfortable for normal text" : "Better for bold, larger display use")
                            .font(.system(.caption, design: .rounded).weight(.medium))
                    }
                    .foregroundStyle(foreground)
                    .padding(16)
                }
        }
        .padding(AppTheme.Spacing.medium)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.Radius.card, style: .continuous)
                .fill(Color.white.opacity(0.68))
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.card, style: .continuous)
                .strokeBorder(Color.white.opacity(0.82))
        )
    }

    private var detailBackground: some View {
        ZStack {
            AppTheme.Gradients.heroGlow

            Circle()
                .fill(color.color.opacity(0.24))
                .frame(width: 280, height: 280)
                .blur(radius: 32)
                .offset(x: -80, y: -220)

            Circle()
                .fill(color.adjustedBrightness(-0.12).color.opacity(0.18))
                .frame(width: 220, height: 220)
                .blur(radius: 30)
                .offset(x: 120, y: -60)
        }
    }
}

#Preview("Color Detail") {
    ColorDetailSheetView(
        color: PaletteColor(red: 0.14, green: 0.57, blue: 0.76),
        recommendedPair: ReadablePair(
            background: PaletteColor(red: 0.14, green: 0.57, blue: 0.76),
            foreground: .white,
            contrastRatio: 4.9,
            passesWCAG: true
        ),
        onCopyHex: {},
        onCopyRGB: {}
    )
}
