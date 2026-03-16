import SwiftUI
import UIKit

enum ShareService {
    @MainActor
    static func makeSnapshot(
        image: UIImage?,
        palette: [PaletteColor],
        readablePairs: [ReadablePair],
        moodTitle: String
    ) -> UIImage? {
        guard let image, !palette.isEmpty else { return nil }

        let renderer = ImageRenderer(
            content: ShareSnapshotView(
                image: image,
                palette: palette,
                readablePairs: readablePairs,
                moodTitle: moodTitle
            )
            .frame(width: 1080, height: 1500)
        )
        renderer.scale = 1
        renderer.isOpaque = false
        return renderer.uiImage
    }

    struct ActivityView: UIViewControllerRepresentable {
        let items: [Any]

        func makeUIViewController(context: Context) -> UIActivityViewController {
            UIActivityViewController(activityItems: items, applicationActivities: nil)
        }

        func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
    }
}

private struct ShareSnapshotView: View {
    let image: UIImage
    let palette: [PaletteColor]
    let readablePairs: [ReadablePair]
    let moodTitle: String

    var body: some View {
        ZStack {
            AppTheme.Gradients.heroGlow

            Circle()
                .fill(palette.first?.color.opacity(0.24) ?? AppTheme.Colors.accentBlue.opacity(0.2))
                .frame(width: 360, height: 360)
                .blur(radius: 40)
                .offset(x: -180, y: -400)

            Circle()
                .fill(palette.dropFirst().first?.color.opacity(0.2) ?? AppTheme.Colors.accentCoral.opacity(0.18))
                .frame(width: 320, height: 320)
                .blur(radius: 38)
                .offset(x: 200, y: -180)

            VStack(alignment: .leading, spacing: 34) {
                header
                photoCard
                paletteCard
                readablePairsCard
                footer
            }
            .padding(54)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 14) {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(AppTheme.Gradients.heroButton)
                    .frame(width: 64, height: 64)
                    .overlay {
                        Image(systemName: "swatchpalette.fill")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(Color.white)
                    }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Hue Grab")
                        .font(.system(size: 56, weight: .heavy, design: .rounded))
                        .fontWidth(.compressed)
                        .foregroundStyle(AppTheme.Colors.ink)

                    Text("Fast local palette extraction")
                        .font(.system(size: 24, weight: .semibold, design: .rounded))
                        .foregroundStyle(AppTheme.Colors.inkMuted)
                }
            }

            HStack(spacing: 12) {
                snapshotBadge(title: moodTitle, systemImage: "sparkles")
                snapshotBadge(title: "On-device only", systemImage: "lock.shield.fill")
            }

            Text("Turn photo mood into usable swatches, safer text pairs, and a clean share-ready layout without uploading anything.")
                .font(.system(size: 28, weight: .medium, design: .rounded))
                .foregroundStyle(AppTheme.Colors.inkMuted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var photoCard: some View {
        RoundedRectangle(cornerRadius: 56, style: .continuous)
            .fill(Color.white.opacity(0.72))
            .frame(height: 530)
            .overlay {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 56, style: .continuous))
            }
            .overlay(
                RoundedRectangle(cornerRadius: 56, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.72), lineWidth: 2)
            )
            .shadow(color: Color.black.opacity(0.1), radius: 30, x: 0, y: 18)
    }

    private var paletteCard: some View {
        snapshotCard {
            VStack(alignment: .leading, spacing: 18) {
                Text("Palette")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.ink)

                PaletteRibbonView(colors: palette, height: 124)

                HStack(spacing: 14) {
                    ForEach(palette.prefix(AppConstants.Palette.colorCount)) { color in
                        Text(color.hex)
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.Colors.ink)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
        }
    }

    private var readablePairsCard: some View {
        snapshotCard {
            VStack(alignment: .leading, spacing: 20) {
                Text("Readable Pairs")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.ink)

                ForEach(readablePairs.prefix(3)) { pair in
                    HStack(spacing: 18) {
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .fill(pair.background.color)
                            .frame(width: 180, height: 112)
                            .overlay {
                                Text("Aa")
                                    .font(.system(size: 42, weight: .heavy, design: .rounded))
                                    .foregroundStyle(pair.foreground.color)
                            }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Text \(pair.foreground.hex) on \(pair.background.hex)")
                                .font(.system(size: 25, weight: .semibold, design: .rounded))
                                .foregroundStyle(AppTheme.Colors.ink)

                            Text("\(pair.passesWCAG ? "PASS" : "CAUTION") • \(pair.contrastDisplayValue)")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundStyle(pair.passesWCAG ? AppTheme.Colors.success : AppTheme.Colors.failure)
                        }
                    }
                }
            }
        }
    }

    private var footer: some View {
        Text("Hue Grab keeps extraction local on-device. Share only when you decide to.")
            .font(.system(size: 22, weight: .semibold, design: .rounded))
            .foregroundStyle(AppTheme.Colors.inkSoft)
    }

    private func snapshotCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 18, content: content)
            .padding(28)
            .background(
                RoundedRectangle(cornerRadius: 36, style: .continuous)
                    .fill(Color.white.opacity(0.76))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 36, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.82))
            )
    }

    private func snapshotBadge(title: String, systemImage: String) -> some View {
        Label(title, systemImage: systemImage)
            .font(.system(size: 18, weight: .bold, design: .rounded))
            .foregroundStyle(AppTheme.Colors.ink)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white.opacity(0.76), in: Capsule(style: .continuous))
    }
}
