import PhotosUI
import SwiftUI

struct PaletteStudioView: View {
    @StateObject private var viewModel = PaletteViewModel()
    @State private var activeLegalDocument: LegalDocument?

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                StudioBackground(colors: viewModel.paletteColors)
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: AppConstants.Spacing.xxLarge) {
                        header
                        photoCard
                        paletteSection
                        readablePairsSection
                        footerActions
                        legalSection
                        privacyNote
                    }
                    .padding(.horizontal, AppConstants.Spacing.large)
                    .padding(.top, AppConstants.Spacing.large)
                    .padding(.bottom, 132)
                }

                if let toast = viewModel.toast {
                    CopyToastView(message: toast.message)
                        .padding(.bottom, AppConstants.Spacing.xLarge)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationTitle("Hue Grab")
            .navigationBarTitleDisplayMode(.large)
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

    private var header: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
            Text("Fastest bridge from photo mood to usable color decisions.")
                .font(.system(.title2, design: .rounded).weight(.bold))
                .foregroundStyle(AppConstants.Colors.primaryText)

            Text("Pick a photo and Hue Grab pulls five polished swatches plus contrast-safe text pairs instantly.")
                .font(.system(.body, design: .rounded).weight(.medium))
                .foregroundStyle(AppConstants.Colors.secondaryText)
        }
    }

    private var photoCard: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.medium) {
            PhotoCardView(
                image: viewModel.previewImage,
                isLoading: viewModel.isLoading,
                errorMessage: viewModel.errorMessage,
                paletteCount: viewModel.paletteColors.count
            )
            .animation(.easeInOut(duration: AppConstants.Animation.imageCrossfade), value: viewModel.previewImage != nil)

            Text("All image analysis stays local on this iPhone. Nothing is uploaded.")
                .font(.system(.footnote, design: .rounded).weight(.medium))
                .foregroundStyle(AppConstants.Colors.secondaryText)
        }
    }

    @ViewBuilder
    private var paletteSection: some View {
        if !viewModel.paletteColors.isEmpty {
            VStack(alignment: .leading, spacing: AppConstants.Spacing.medium) {
                sectionHeader(
                    title: "Extracted Colors",
                    subtitle: "Tap to copy. Open details for RGB values and preview text."
                )

                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 150), spacing: AppConstants.Spacing.medium)],
                    spacing: AppConstants.Spacing.medium
                ) {
                    ForEach(Array(viewModel.paletteColors.enumerated()), id: \.element.id) { index, color in
                        ColorChipView(
                            color: color,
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
    }

    @ViewBuilder
    private var readablePairsSection: some View {
        if !viewModel.readablePairs.isEmpty {
            VStack(alignment: .leading, spacing: AppConstants.Spacing.medium) {
                sectionHeader(
                    title: "Readable Pairs",
                    subtitle: "Each background color gets the best black or white text recommendation."
                )

                VStack(spacing: AppConstants.Spacing.medium) {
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
    }

    private var footerActions: some View {
        let photoActionTitle = viewModel.previewImage == nil ? "New Photo" : "Replace"

        return VStack(alignment: .leading, spacing: AppConstants.Spacing.medium) {
            sectionHeader(
                title: "Actions",
                subtitle: "Swap the source image, remix the order, or share a snapshot."
            )

            HStack(spacing: AppConstants.Spacing.medium) {
                PhotosPicker(selection: $viewModel.photoPickerItem, matching: .images) {
                    FooterActionLabel(
                        title: photoActionTitle,
                        systemImage: "photo.on.rectangle.angled"
                    )
                }
                .buttonStyle(.plain)
                .onChange(of: viewModel.photoPickerItem) { _, newValue in
                    viewModel.loadPhoto(from: newValue)
                }

                Button {
                    viewModel.shufflePalette()
                } label: {
                    FooterActionLabel(title: "Shuffle", systemImage: "shuffle")
                }
                .buttonStyle(.plain)
                .disabled(!viewModel.hasPalette)
                .opacity(viewModel.hasPalette ? 1 : 0.45)

                Button {
                    let snapshot = ShareService.makeSnapshot(
                        image: viewModel.previewImage,
                        palette: viewModel.paletteColors,
                        readablePairs: viewModel.readablePairs
                    )
                    viewModel.presentShareSheet(with: snapshot)
                } label: {
                    FooterActionLabel(title: "Share", systemImage: "square.and.arrow.up")
                }
                .buttonStyle(.plain)
                .disabled(!viewModel.hasPalette)
                .opacity(viewModel.hasPalette ? 1 : 0.45)
            }
        }
    }

    private var legalSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.medium) {
            sectionHeader(
                title: "Legal",
                subtitle: "Review the app privacy policy and usage terms in one tap."
            )

            HStack(spacing: AppConstants.Spacing.medium) {
                ForEach([LegalDocument.privacyPolicy, .termsOfUse]) { document in
                    Button {
                        activeLegalDocument = document
                    } label: {
                        FooterActionLabel(
                            title: document.buttonTitle,
                            systemImage: document.buttonSystemImage
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var privacyNote: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
            Text("Built for fast, privacy-minded palette extraction.")
                .font(.system(.footnote, design: .rounded).weight(.semibold))
                .foregroundStyle(AppConstants.Colors.primaryText)

            Text("Select a photo, extract colors locally on-device, then copy or share only when you choose.")
                .font(.system(.footnote, design: .rounded))
                .foregroundStyle(AppConstants.Colors.secondaryText)
        }
        .padding(.bottom, AppConstants.Spacing.large)
    }

    private func sectionHeader(title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(.headline, design: .rounded).weight(.semibold))
                .foregroundStyle(AppConstants.Colors.primaryText)

            Text(subtitle)
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(AppConstants.Colors.secondaryText)
        }
    }
}

private struct FooterActionLabel: View {
    let title: String
    let systemImage: String

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 18, weight: .semibold))
                .frame(width: 42, height: 42)
                .background(Color.white.opacity(0.16), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

            Text(title)
                .font(.system(.footnote, design: .rounded).weight(.semibold))
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .foregroundStyle(AppConstants.Colors.primaryText)
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppConstants.Spacing.medium)
        .background(AppConstants.Colors.cardBackground, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Color.white.opacity(0.2))
        )
        .shadow(
            color: Color.black.opacity(0.06),
            radius: AppConstants.Shadow.radius,
            x: 0,
            y: AppConstants.Shadow.y
        )
    }
}

private struct StudioBackground: View {
    let colors: [PaletteColor]

    private var leadingColor: Color {
        colors.first?.color.opacity(0.18) ?? Color(red: 0.32, green: 0.63, blue: 0.96).opacity(0.16)
    }

    private var trailingColor: Color {
        colors.dropFirst().first?.color.opacity(0.16) ?? Color(red: 0.97, green: 0.71, blue: 0.41).opacity(0.14)
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.97, green: 0.98, blue: 1.0),
                    Color(red: 0.94, green: 0.95, blue: 0.98),
                    Color.white
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(leadingColor)
                .frame(width: 320, height: 320)
                .offset(x: -110, y: -180)
                .blur(radius: 36)

            Circle()
                .fill(trailingColor)
                .frame(width: 260, height: 260)
                .offset(x: 120, y: -60)
                .blur(radius: 28)
        }
    }
}

#Preview("Studio Empty") {
    PaletteStudioView()
}
