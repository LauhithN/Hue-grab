import SwiftUI
import UIKit

enum ShareService {
    @MainActor
    static func makeSnapshot(
        image: UIImage?,
        palette: [PaletteColor],
        readablePairs: [ReadablePair]
    ) -> UIImage? {
        guard let image, !palette.isEmpty else { return nil }

        let renderer = ImageRenderer(
            content: ShareSnapshotView(
                image: image,
                palette: palette,
                readablePairs: readablePairs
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

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.97, green: 0.98, blue: 1),
                    Color(red: 0.93, green: 0.95, blue: 0.99)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(alignment: .leading, spacing: 36) {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Hue Grab")
                        .font(.system(size: 64, weight: .heavy, design: .rounded))
                        .foregroundStyle(Color(red: 0.1, green: 0.14, blue: 0.2))

                    Text("Extract beautiful, usable color palettes from any photo in seconds.")
                        .font(.system(size: 30, weight: .medium, design: .rounded))
                        .foregroundStyle(Color(red: 0.35, green: 0.4, blue: 0.48))
                }

                RoundedRectangle(cornerRadius: 54, style: .continuous)
                    .fill(Color.white.opacity(0.7))
                    .frame(height: 530)
                    .overlay {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .clipShape(RoundedRectangle(cornerRadius: 54, style: .continuous))
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 54, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.65), lineWidth: 2)
                    )
                    .shadow(color: Color.black.opacity(0.08), radius: 28, x: 0, y: 20)

                HStack(spacing: 18) {
                    ForEach(palette.prefix(AppConstants.Palette.colorCount)) { color in
                        VStack(alignment: .leading, spacing: 12) {
                            RoundedRectangle(cornerRadius: 28, style: .continuous)
                                .fill(color.color)
                                .frame(height: 132)
                            Text(color.hex)
                                .font(.system(size: 25, weight: .bold, design: .rounded))
                                .foregroundStyle(Color(red: 0.11, green: 0.15, blue: 0.21))
                        }
                        .frame(maxWidth: .infinity)
                    }
                }

                VStack(alignment: .leading, spacing: 18) {
                    Text("Readable Pairs")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundStyle(Color(red: 0.11, green: 0.15, blue: 0.21))

                    ForEach(readablePairs.prefix(3)) { pair in
                        HStack(spacing: 20) {
                            RoundedRectangle(cornerRadius: 28, style: .continuous)
                                .fill(pair.background.color)
                                .frame(width: 170, height: 110)
                                .overlay {
                                    Text("Aa")
                                        .font(.system(size: 40, weight: .heavy, design: .rounded))
                                        .foregroundStyle(pair.foreground.color)
                                }

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Text \(pair.foreground.hex) on \(pair.background.hex)")
                                    .font(.system(size: 28, weight: .semibold, design: .rounded))
                                    .foregroundStyle(Color(red: 0.11, green: 0.15, blue: 0.21))

                                Text("\(pair.badgeText)  |  \(pair.contrastDisplayValue)")
                                    .font(.system(size: 22, weight: .bold, design: .rounded))
                                    .foregroundStyle(
                                        pair.passesWCAG
                                        ? Color(red: 0.12, green: 0.58, blue: 0.3)
                                        : Color(red: 0.72, green: 0.24, blue: 0.24)
                                    )
                            }
                        }
                        .padding(22)
                        .background(Color.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 30, style: .continuous))
                    }
                }

                Spacer(minLength: 0)

                Text("All color extraction happens locally on-device.")
                    .font(.system(size: 22, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color(red: 0.35, green: 0.4, blue: 0.48))
            }
            .padding(54)
        }
    }
}
