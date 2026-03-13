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
                VStack(alignment: .leading, spacing: AppConstants.Spacing.xLarge) {
                    RoundedRectangle(cornerRadius: AppConstants.CornerRadius.hero, style: .continuous)
                        .fill(color.color)
                        .frame(height: 220)
                        .overlay(alignment: .bottomLeading) {
                            Text(recommendedPair.badgeText)
                                .font(.system(.subheadline, design: .rounded).weight(.bold))
                                .foregroundStyle(recommendedPair.passesWCAG ? AppConstants.Colors.success : AppConstants.Colors.failure)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(
                                    Color.white.opacity(0.88),
                                    in: Capsule()
                                )
                                .padding(AppConstants.Spacing.large)
                        }

                    VStack(alignment: .leading, spacing: AppConstants.Spacing.medium) {
                        Text(color.hex)
                            .font(.system(.largeTitle, design: .rounded).weight(.bold))
                            .foregroundStyle(AppConstants.Colors.primaryText)

                        Text("RGB \(color.rgbDisplayValue)")
                            .font(.system(.title3, design: .rounded).weight(.medium))
                            .foregroundStyle(AppConstants.Colors.secondaryText)
                    }

                    HStack(spacing: AppConstants.Spacing.medium) {
                        Button(action: onCopyHex) {
                            detailButton(title: "Copy HEX", systemImage: "doc.on.doc")
                        }
                        .buttonStyle(.plain)

                        Button(action: onCopyRGB) {
                            detailButton(title: "Copy RGB", systemImage: "slider.horizontal.3")
                        }
                        .buttonStyle(.plain)
                    }

                    VStack(alignment: .leading, spacing: AppConstants.Spacing.medium) {
                        Text("Text Preview")
                            .font(.system(.headline, design: .rounded).weight(.semibold))
                            .foregroundStyle(AppConstants.Colors.primaryText)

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
                .padding(AppConstants.Spacing.large)
            }
            .background(
                LinearGradient(
                    colors: [Color.white, Color(red: 0.95, green: 0.96, blue: 0.99)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            )
            .navigationTitle("Color Detail")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func detailButton(title: String, systemImage: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .semibold))
            Text(title)
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
        }
        .foregroundStyle(AppConstants.Colors.primaryText)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(AppConstants.Colors.cardBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color.white.opacity(0.24))
        )
    }

    private func previewCard(title: String, foreground: Color, ratio: String, isPassing: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(title)
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                Spacer()
                Text(ratio)
                    .font(.system(.subheadline, design: .rounded).weight(.bold))
            }
            .foregroundStyle(AppConstants.Colors.primaryText)

            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(color.color)
                .frame(height: 96)
                .overlay(alignment: .bottomLeading) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Hue Grab")
                            .font(.system(.headline, design: .rounded).weight(.bold))
                        Text(isPassing ? "Contrast-safe for normal text" : "Looks nice, but avoid small text")
                            .font(.system(.caption, design: .rounded).weight(.medium))
                    }
                    .foregroundStyle(foreground)
                    .padding(16)
                }
        }
        .padding(14)
        .background(AppConstants.Colors.cardBackground, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(Color.white.opacity(0.22))
        )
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
