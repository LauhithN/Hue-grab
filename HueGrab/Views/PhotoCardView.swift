import SwiftUI

struct PhotoCardView: View {
    let image: UIImage?
    let palette: [PaletteColor]
    let isLoading: Bool
    let errorMessage: String?
    let moodTitle: String
    let moodSubtitle: String

    private var statusTitle: String {
        if isLoading {
            return "Extracting"
        }

        if !palette.isEmpty {
            return "\(palette.count) ready"
        }

        return "Ready in seconds"
    }

    private var statusIcon: String {
        if isLoading {
            return "wand.and.stars"
        }

        if !palette.isEmpty {
            return "checkmark.circle.fill"
        }

        return "sparkles"
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: AppTheme.Radius.hero, style: .continuous)

        ZStack(alignment: .bottomLeading) {
            shape
                .fill(AppTheme.Gradients.cardSurface)

            Group {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .transition(.opacity)
                } else {
                    EmptyStateView()
                        .padding(AppTheme.Spacing.medium)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()

            AppTheme.Gradients.darkOverlay

            VStack(alignment: .leading, spacing: AppTheme.Spacing.medium) {
                HStack {
                    StudioBadge(
                        title: "Local-only",
                        systemImage: "lock.shield.fill",
                        tint: AppTheme.Colors.accentGold
                    )

                    Spacer()

                    StudioBadge(
                        title: statusTitle,
                        systemImage: statusIcon,
                        tint: isLoading ? AppTheme.Colors.accentGold : AppTheme.Colors.accentMint
                    )
                }

                Spacer()

                if !palette.isEmpty && !isLoading {
                    paletteReveal
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .padding(AppTheme.Spacing.medium)

            if let errorMessage, !isLoading {
                errorOverlay(message: errorMessage)
                    .padding(AppTheme.Spacing.large)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            }

            if isLoading {
                loadingOverlay
                    .transition(.opacity)
            }
        }
        .frame(height: image == nil ? 420 : 440)
        .clipShape(shape)
        .overlay(
            shape.strokeBorder(Color.white.opacity(0.5), lineWidth: 1)
        )
        .shadow(
            color: Color.black.opacity(0.1),
            radius: 30,
            x: 0,
            y: 18
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilitySummary)
    }

    private var paletteReveal: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
            Text(moodTitle)
                .font(.system(.headline, design: .rounded).weight(.bold))
                .foregroundStyle(Color.white)

            Text(moodSubtitle)
                .font(.system(.footnote, design: .rounded).weight(.medium))
                .foregroundStyle(Color.white.opacity(0.84))
                .fixedSize(horizontal: false, vertical: true)

            PaletteRibbonView(colors: palette, height: 56, showsHex: false)
        }
        .padding(AppTheme.Spacing.medium)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: AppTheme.Radius.medium, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.medium, style: .continuous)
                .strokeBorder(Color.white.opacity(0.22))
        )
    }

    private var loadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.16)

            VStack(spacing: AppTheme.Spacing.small) {
                ProgressView()
                    .tint(.white)
                    .scaleEffect(1.15)

                Text("Extracting palette...")
                    .font(.system(.footnote, design: .rounded).weight(.bold))
                    .foregroundStyle(.white)

                Text("Five polished swatches and readable pairs are on the way.")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color.white.opacity(0.82))
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 20)
            .background(Color.black.opacity(0.34), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
    }

    private func errorOverlay(message: String) -> some View {
        VStack(spacing: AppTheme.Spacing.small) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 24, weight: .bold))
            Text(message)
                .font(.system(.footnote, design: .rounded).weight(.bold))
                .multilineTextAlignment(.center)
        }
        .foregroundStyle(Color.white)
        .padding(AppTheme.Spacing.large)
        .background(Color.black.opacity(0.48), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var accessibilitySummary: String {
        if let errorMessage {
            return "Preview card. \(errorMessage)"
        }

        if isLoading {
            return "Preview card. Extracting palette from the selected photo."
        }

        if !palette.isEmpty {
            return "Preview card. \(palette.count) palette colors ready."
        }

        return "Preview card. Choose a photo to extract a palette locally on this device."
    }
}

#Preview("Photo Card") {
    PhotoCardView(
        image: UIImage(systemName: "photo"),
        palette: [
            PaletteColor(red: 0.95, green: 0.72, blue: 0.37),
            PaletteColor(red: 0.27, green: 0.45, blue: 0.91),
            PaletteColor(red: 0.16, green: 0.72, blue: 0.56),
            PaletteColor(red: 0.88, green: 0.41, blue: 0.48),
            PaletteColor(red: 0.19, green: 0.22, blue: 0.31)
        ],
        isLoading: false,
        errorMessage: nil,
        moodTitle: "Sunlit pop",
        moodSubtitle: "Bright, vivid tones with strong screenshot energy."
    )
    .padding()
}
