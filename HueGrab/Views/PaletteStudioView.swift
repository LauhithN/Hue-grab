import PhotosUI
import SwiftUI

struct PaletteStudioView: View {
    @StateObject private var viewModel = PaletteViewModel()
    @State private var activeLegalDocument: LegalDocument?

    private var paletteMood: PaletteMood {
        PaletteMood(colors: viewModel.paletteColors)
    }

    private var heroPhotoTitle: String {
        viewModel.previewImage == nil ? "Choose a photo" : "Try another photo"
    }

    private var heroPhotoSubtitle: String {
        viewModel.previewImage == nil
        ? "Fast local extraction. No upload, no account, no clutter."
        : "Swap the source image and compare moods without leaving the screen."
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                StudioBackground(colors: viewModel.paletteColors)
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.xLarge) {
                        heroSection

                        if viewModel.hasPalette {
                            resultShowcaseSection
                            paletteSection
                            readablePairsSection
                            actionSection
                        }

                        trustSection
                    }
                    .padding(.horizontal, AppTheme.Spacing.large)
                    .padding(.top, AppTheme.Spacing.medium)
                    .padding(.bottom, 132)
                }

                if let toast = viewModel.toast {
                    CopyToastView(message: toast.message, systemImage: toast.systemImage)
                        .padding(.bottom, AppTheme.Spacing.xLarge)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .onChange(of: viewModel.photoPickerItem) { _, newValue in
                viewModel.loadPhoto(from: newValue)
            }
            .sheet(item: $viewModel.selectedDetailColor) { color in
                if let pair = viewModel.readablePair(for: color) {
                    ColorDetailSheetView(
                        color: color,
                        recommendedPair: pair,
                        onCopyHex: { viewModel.copyHex(for: color) },
                        onCopyRGB: { viewModel.copyRGB(for: color) }
                    )
                }
            }
            .sheet(item: $viewModel.sharePayload) { payload in
                ShareService.ActivityView(items: [payload.image, AppConstants.Copy.shareCaption])
                    .ignoresSafeArea()
            }
            .sheet(item: $activeLegalDocument) { document in
                LegalDocumentSheetView(document: document)
            }
        }
    }
}

private extension PaletteStudioView {
    var heroSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.large) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: AppTheme.Spacing.small) {
                    brandPill
                    StudioBadge(
                        title: "On-device only",
                        systemImage: "lock.shield.fill",
                        tint: AppTheme.Colors.accentBlue
                    )
                }

                VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
                    brandPill
                    StudioBadge(
                        title: "On-device only",
                        systemImage: "lock.shield.fill",
                        tint: AppTheme.Colors.accentBlue
                    )
                }
            }

            VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
                Text("Photo mood,\nturned into usable color.")
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .fontWidth(.compressed)
                    .foregroundStyle(AppTheme.Colors.ink)
                    .fixedSize(horizontal: false, vertical: true)

                Text("Pick one image and Hue Grab delivers polished swatches, contrast-safe text pairs, and a share-worthy palette snapshot in seconds.")
                    .font(.system(.body, design: .rounded).weight(.medium))
                    .foregroundStyle(AppTheme.Colors.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }

            ViewThatFits(in: .horizontal) {
                HStack(spacing: AppTheme.Spacing.xSmall) {
                    heroMetrics
                }

                VStack(alignment: .leading, spacing: AppTheme.Spacing.xSmall) {
                    heroMetrics
                }
            }

            PhotosPicker(selection: $viewModel.photoPickerItem, matching: .images) {
                StudioActionTileLabel(
                    title: heroPhotoTitle,
                    subtitle: heroPhotoSubtitle,
                    systemImage: "photo.stack.fill",
                    emphasis: .primary,
                    isEnabled: true
                )
            }
            .buttonStyle(StudioPressableButtonStyle())

            PhotoCardView(
                image: viewModel.previewImage,
                palette: viewModel.paletteColors,
                isLoading: viewModel.isLoading,
                errorMessage: viewModel.errorMessage,
                moodTitle: paletteMood.title,
                moodSubtitle: paletteMood.subtitle
            )
            .animation(.easeInOut(duration: AppConstants.Animation.imageCrossfade), value: viewModel.previewImage != nil)
        }
    }

    @ViewBuilder
    var heroMetrics: some View {
        StudioMetricPill(title: "5 curated swatches", systemImage: "swatchpalette.fill")
        StudioMetricPill(title: "Readable text pairs", systemImage: "textformat.alt")
        StudioMetricPill(title: "Private by default", systemImage: "hand.raised.fill")
    }

    var resultShowcaseSection: some View {
        StudioCard {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.medium) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.xSmall) {
                        StudioBadge(
                            title: paletteMood.title,
                            systemImage: "sparkles",
                            tint: AppTheme.Colors.accentCoral
                        )

                        Text("A polished palette, ready to use.")
                            .font(.system(.title3, design: .rounded).weight(.bold))
                            .foregroundStyle(AppTheme.Colors.ink)

                        Text("Tap a swatch to copy HEX, open details for RGB and text previews, then share the full set when it feels right.")
                            .font(.system(.subheadline, design: .rounded).weight(.medium))
                            .foregroundStyle(AppTheme.Colors.inkMuted)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: AppTheme.Spacing.medium)

                    StudioBadge(
                        title: "Screenshot-worthy",
                        systemImage: "square.on.square",
                        tint: AppTheme.Colors.accentGold
                    )
                }

                PaletteRibbonView(colors: viewModel.paletteColors, height: 96)

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: AppTheme.Spacing.xSmall) {
                        resultMetrics
                    }

                    VStack(alignment: .leading, spacing: AppTheme.Spacing.xSmall) {
                        resultMetrics
                    }
                }

                Text("Try another photo to compare moods, or remix this order before you share it.")
                    .font(.system(.footnote, design: .rounded).weight(.semibold))
                    .foregroundStyle(AppTheme.Colors.inkSoft)
            }
        }
    }

    @ViewBuilder
    var resultMetrics: some View {
        StudioMetricPill(title: "Local result", systemImage: "bolt.fill")
        StudioMetricPill(title: "Tap to copy", systemImage: "doc.on.doc.fill")
        StudioMetricPill(title: "Share snapshot", systemImage: "square.and.arrow.up.fill")
    }

    var paletteSection: some View {
        StudioCard {
            StudioSectionHeader(
                eyebrow: "Palette",
                title: "Swatches with more useful context",
                subtitle: "Each chip shows the extracted tone, RGB, and the best high-contrast text direction at a glance."
            )

            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 160), spacing: AppTheme.Spacing.small)],
                spacing: AppTheme.Spacing.small
            ) {
                ForEach(Array(viewModel.paletteColors.enumerated()), id: \.element.id) { index, color in
                    ColorChipView(
                        color: color,
                        recommendedPair: viewModel.readablePair(for: color),
                        isCopied: viewModel.lastCopiedHex == color.hex,
                        index: index,
                        animationSeed: viewModel.animationSeed,
                        onCopy: { viewModel.copyHex(for: color) },
                        onDetails: { viewModel.presentDetail(for: color) }
                    )
                }
            }
        }
    }

    var readablePairsSection: some View {
        StudioCard {
            StudioSectionHeader(
                eyebrow: "Readability",
                title: "Contrast-safe pair guidance",
                subtitle: "The app picks the stronger black or white text option for each swatch so you can move faster with safer defaults."
            )

            VStack(spacing: AppTheme.Spacing.small) {
                ForEach(Array(viewModel.readablePairs.enumerated()), id: \.element.id) { index, pair in
                    ReadablePairCardView(
                        pair: pair,
                        index: index,
                        animationSeed: viewModel.animationSeed
                    )
                }
            }
        }
    }

    var actionSection: some View {
        StudioCard {
            StudioSectionHeader(
                eyebrow: "Actions",
                title: "Keep exploring without losing momentum",
                subtitle: "Replace the source photo, remix the order for a different read, or export a clean snapshot."
            )

            PhotosPicker(selection: $viewModel.photoPickerItem, matching: .images) {
                StudioActionTileLabel(
                    title: "Try another photo",
                    subtitle: "Drop in a new image and instantly compare the next mood.",
                    systemImage: "photo.on.rectangle.angled",
                    emphasis: .primary,
                    isEnabled: true
                )
            }
            .buttonStyle(StudioPressableButtonStyle())

            ViewThatFits(in: .horizontal) {
                HStack(spacing: AppTheme.Spacing.small) {
                    remixButton
                    shareButton
                }

                VStack(spacing: AppTheme.Spacing.small) {
                    remixButton
                    shareButton
                }
            }
        }
    }

    var remixButton: some View {
        Button {
            viewModel.shufflePalette()
        } label: {
            StudioActionTileLabel(
                title: "Remix order",
                subtitle: "A light reshuffle for browsing and screenshot framing.",
                systemImage: "shuffle",
                emphasis: .secondary,
                isEnabled: viewModel.hasPalette
            )
        }
        .buttonStyle(StudioPressableButtonStyle())
        .disabled(!viewModel.hasPalette)
    }

    var shareButton: some View {
        Button {
            let snapshot = ShareService.makeSnapshot(
                image: viewModel.previewImage,
                palette: viewModel.paletteColors,
                readablePairs: viewModel.readablePairs,
                moodTitle: paletteMood.title
            )
            viewModel.presentShareSheet(with: snapshot)
        } label: {
            StudioActionTileLabel(
                title: "Share snapshot",
                subtitle: "Export the photo, swatches, and readable pairs in one premium layout.",
                systemImage: "square.and.arrow.up",
                emphasis: .secondary,
                isEnabled: viewModel.hasPalette
            )
        }
        .buttonStyle(StudioPressableButtonStyle())
        .disabled(!viewModel.hasPalette)
    }

    var trustSection: some View {
        StudioCard {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
                StudioBadge(
                    title: "Privacy-first",
                    systemImage: "lock.shield.fill",
                    tint: AppTheme.Colors.accentBlue
                )

                Text("Private by default, not as an afterthought.")
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .foregroundStyle(AppTheme.Colors.ink)

                Text("Hue Grab keeps the experience fast and trustworthy: local photo analysis, no account layer, and sharing only when you explicitly choose it.")
                    .font(.system(.subheadline, design: .rounded).weight(.medium))
                    .foregroundStyle(AppTheme.Colors.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(spacing: AppTheme.Spacing.medium) {
                StudioTrustBullet(
                    title: "Everything stays on this iPhone",
                    subtitle: "Photos are analyzed locally for palette extraction and contrast checks.",
                    systemImage: "iphone.gen3"
                )

                StudioTrustBullet(
                    title: "No uploads, no account, no analytics wall",
                    subtitle: "The core flow stays immediate and uncluttered from first launch to share.",
                    systemImage: "bolt.shield.fill"
                )

                StudioTrustBullet(
                    title: "Legal docs stay accessible",
                    subtitle: "Privacy policy and terms remain close by without hijacking the interface.",
                    systemImage: "doc.text.fill"
                )
            }

            ViewThatFits(in: .horizontal) {
                HStack(spacing: AppTheme.Spacing.small) {
                    legalButton(for: .privacyPolicy)
                    legalButton(for: .termsOfUse)
                }

                VStack(spacing: AppTheme.Spacing.small) {
                    legalButton(for: .privacyPolicy)
                    legalButton(for: .termsOfUse)
                }
            }
        }
    }

    func legalButton(for document: LegalDocument) -> some View {
        Button {
            activeLegalDocument = document
        } label: {
            TrustLinkLabel(
                title: document.buttonTitle,
                systemImage: document.buttonSystemImage
            )
        }
        .buttonStyle(StudioPressableButtonStyle())
    }

    var brandPill: some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(AppTheme.Gradients.heroButton)
                    .frame(width: 34, height: 34)

                Image(systemName: "swatchpalette.fill")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color.white)
            }

            VStack(alignment: .leading, spacing: 1) {
                Text("Hue Grab")
                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                    .foregroundStyle(AppTheme.Colors.ink)

                Text("Fast local palettes")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.inkSoft)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            Capsule(style: .continuous)
                .fill(Color.white.opacity(0.72))
        )
        .overlay(
            Capsule(style: .continuous)
                .strokeBorder(Color.white.opacity(0.88))
        )
    }
}

private struct TrustLinkLabel: View {
    let title: String
    let systemImage: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 15, weight: .bold))
            Text(title)
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
            Spacer(minLength: AppTheme.Spacing.small)
            Image(systemName: "arrow.up.right")
                .font(.system(size: 12, weight: .bold))
        }
        .foregroundStyle(AppTheme.Colors.ink)
        .padding(.horizontal, AppTheme.Spacing.medium)
        .padding(.vertical, AppTheme.Spacing.small)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.Radius.medium, style: .continuous)
                .fill(Color.white.opacity(0.62))
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.medium, style: .continuous)
                .strokeBorder(Color.white.opacity(0.86))
        )
    }
}

private struct StudioBackground: View {
    let colors: [PaletteColor]
    @State private var isAnimated = false

    private var leadingColor: Color {
        colors.first?.color.opacity(0.3) ?? AppTheme.Colors.accentBlue.opacity(0.26)
    }

    private var trailingColor: Color {
        colors.dropFirst().first?.color.opacity(0.28) ?? AppTheme.Colors.accentCoral.opacity(0.24)
    }

    private var accentColor: Color {
        colors.dropFirst(2).first?.color.opacity(0.22) ?? AppTheme.Colors.accentMint.opacity(0.2)
    }

    var body: some View {
        ZStack {
            AppTheme.Gradients.heroGlow

            Circle()
                .fill(leadingColor)
                .frame(width: 360, height: 360)
                .blur(radius: 34)
                .offset(x: isAnimated ? -130 : -90, y: isAnimated ? -230 : -180)

            Circle()
                .fill(trailingColor)
                .frame(width: 280, height: 280)
                .blur(radius: 30)
                .offset(x: isAnimated ? 150 : 110, y: isAnimated ? -40 : -80)

            Circle()
                .fill(accentColor)
                .frame(width: 240, height: 240)
                .blur(radius: 32)
                .offset(x: isAnimated ? 10 : 36, y: isAnimated ? 240 : 210)

            Rectangle()
                .fill(Color.white.opacity(0.4))
                .blur(radius: 100)
                .offset(y: 360)
        }
        .onAppear {
            withAnimation(AppTheme.Motion.orbDrift) {
                isAnimated = true
            }
        }
    }
}

private struct PaletteMood {
    let title: String
    let subtitle: String

    init(colors: [PaletteColor]) {
        guard !colors.isEmpty else {
            title = "Ready for a fresh photo"
            subtitle = "Choose an image to preview a local, polished palette before you share anything."
            return
        }

        let averageSaturation = colors.map(\.saturation).reduce(0, +) / Double(colors.count)
        let averageLuminance = colors.map(\.luminance).reduce(0, +) / Double(colors.count)

        switch (averageSaturation, averageLuminance) {
        case (let saturation, let luminance) where saturation > 0.52 && luminance > 0.62:
            title = "Sunlit pop"
            subtitle = "Bright, vivid tones with strong screenshot energy."
        case (let saturation, let luminance) where saturation > 0.48 && luminance < 0.42:
            title = "Moody vivid"
            subtitle = "Deep color with enough punch to anchor titles, accents, and artwork."
        case (let saturation, _) where saturation < 0.18:
            title = "Soft neutrals"
            subtitle = "A quieter palette suited to product surfaces, interiors, and subtle branding."
        case (_, let luminance) where luminance < 0.34:
            title = "Low-light depth"
            subtitle = "Darker values with higher payoff for contrast-driven interfaces."
        case (let saturation, _) where saturation > 0.46:
            title = "Vivid balance"
            subtitle = "Colorful without feeling chaotic, useful for accents and highlights."
        default:
            title = "Balanced tones"
            subtitle = "A flexible mix of color and restraint for practical palette decisions."
        }
    }
}

#Preview("Studio Empty") {
    PaletteStudioView()
}
