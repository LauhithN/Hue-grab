import SwiftUI

struct EmptyStateView: View {
    private let samplePalette = [
        PaletteColor(red: 0.95, green: 0.72, blue: 0.37),
        PaletteColor(red: 0.27, green: 0.45, blue: 0.91),
        PaletteColor(red: 0.16, green: 0.72, blue: 0.56),
        PaletteColor(red: 0.88, green: 0.41, blue: 0.48),
        PaletteColor(red: 0.19, green: 0.22, blue: 0.31)
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.white.opacity(0.95),
                    Color(red: 0.95, green: 0.97, blue: 1.0),
                    Color(red: 0.98, green: 0.99, blue: 1.0)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(AppTheme.Colors.accentGold.opacity(0.18))
                .frame(width: 200, height: 200)
                .blur(radius: 26)
                .offset(x: -90, y: -90)

            Circle()
                .fill(AppTheme.Colors.accentBlue.opacity(0.16))
                .frame(width: 220, height: 220)
                .blur(radius: 28)
                .offset(x: 110, y: 30)

            VStack(alignment: .leading, spacing: AppTheme.Spacing.large) {
                HStack {
                    StudioBadge(
                        title: "Fast local preview",
                        systemImage: "bolt.fill",
                        tint: AppTheme.Colors.accentBlue
                    )

                    Spacer()

                    StudioBadge(
                        title: "No upload",
                        systemImage: "lock.fill",
                        tint: AppTheme.Colors.accentMint
                    )
                }

                VStack(alignment: .leading, spacing: AppTheme.Spacing.xSmall) {
                    Text("Your next palette starts here.")
                        .font(.system(.title2, design: .rounded).weight(.bold))
                        .foregroundStyle(AppTheme.Colors.ink)

                    Text("Drop in any photo to instantly pull five refined swatches, safer text pairs, and a clean snapshot worth sharing.")
                        .font(.system(.subheadline, design: .rounded).weight(.medium))
                        .foregroundStyle(AppTheme.Colors.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }

                mockDeck

                Text("Great for product moods, interiors, outfits, moodboards, and creator references.")
                    .font(.system(.footnote, design: .rounded).weight(.semibold))
                    .foregroundStyle(AppTheme.Colors.inkSoft)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }

    private var mockDeck: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: AppTheme.Radius.card, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            samplePalette[0].color.opacity(0.86),
                            samplePalette[1].color.opacity(0.82),
                            samplePalette[3].color.opacity(0.74)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 180)
                .rotationEffect(.degrees(-5))
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.Radius.card, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.42))
                )
                .padding(.leading, 28)
                .padding(.top, 8)

            VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
                Text("Palette preview")
                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                    .foregroundStyle(AppTheme.Colors.ink)

                PaletteRibbonView(colors: samplePalette, height: 48, showsHex: false)

                HStack(spacing: AppTheme.Spacing.xSmall) {
                    miniStat(title: "5 colors")
                    miniStat(title: "Readable pairs")
                }
            }
            .padding(AppTheme.Spacing.medium)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: AppTheme.Radius.card, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.card, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.72))
            )
            .shadow(color: Color.black.opacity(0.08), radius: 18, x: 0, y: 10)
        }
        .padding(.top, 4)
    }

    private func miniStat(title: String) -> some View {
        Text(title)
            .font(.system(size: 11, weight: .bold, design: .rounded))
            .foregroundStyle(AppTheme.Colors.ink)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(Color.white.opacity(0.68), in: Capsule(style: .continuous))
    }
}

#Preview("Empty State") {
    EmptyStateView()
        .frame(height: 360)
        .padding()
}
