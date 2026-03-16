import Foundation
import PhotosUI
import SwiftUI
import UIKit

@MainActor
final class PaletteViewModel: ObservableObject {
    struct ToastState: Identifiable, Equatable {
        let id = UUID()
        let message: String
        let systemImage: String
    }

    struct SharePayload: Identifiable {
        let id = UUID()
        let image: UIImage
    }

    @Published var photoPickerItem: PhotosPickerItem?
    @Published private(set) var previewImage: UIImage?
    @Published private(set) var paletteColors: [PaletteColor] = []
    @Published private(set) var readablePairs: [ReadablePair] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var toast: ToastState?
    @Published private(set) var lastCopiedHex: String?
    @Published var selectedDetailColor: PaletteColor?
    @Published var sharePayload: SharePayload?
    @Published private(set) var animationSeed = 0

    private let extractionService = ColorExtractionService()
    private let contrastService = ContrastService()
    private var loadTask: Task<Void, Never>?
    private var toastTask: Task<Void, Never>?

    var hasPalette: Bool {
        !paletteColors.isEmpty
    }

    deinit {
        loadTask?.cancel()
        toastTask?.cancel()
    }

    func loadPhoto(from item: PhotosPickerItem?) {
        guard let item else { return }

        loadTask?.cancel()
        loadTask = Task { [weak self] in
            await self?.processSelection(item)
        }
    }

    func shufflePalette() {
        guard paletteColors.count > 1 else { return }

        withAnimation(AppTheme.Motion.cardSpring) {
            paletteColors.shuffle()
            readablePairs = contrastService.makeReadablePairs(from: paletteColors)
            animationSeed += 1
        }

        HapticService.shared.selection()
        showToast(message: "Palette remixed", systemImage: "shuffle")
    }

    func presentDetail(for color: PaletteColor) {
        selectedDetailColor = color
    }

    func readablePair(for color: PaletteColor) -> ReadablePair? {
        readablePairs.first(where: { $0.background.hex == color.hex })
    }

    func copyHex(for color: PaletteColor) {
        UIPasteboard.general.string = color.hex
        lastCopiedHex = color.hex
        HapticService.shared.copyImpact()
        showToast(message: "Copied \(color.hex)", systemImage: "checkmark.circle.fill")
    }

    func copyRGB(for color: PaletteColor) {
        let value = color.rgbDisplayValue
        UIPasteboard.general.string = value
        HapticService.shared.copyImpact()
        showToast(message: "Copied RGB \(value)", systemImage: "checkmark.circle.fill")
    }

    func presentShareSheet(with image: UIImage?) {
        guard let image else {
            showToast(message: "Pick a photo first", systemImage: "photo")
            return
        }

        sharePayload = SharePayload(image: image)
        HapticService.shared.selection()
    }

    private func processSelection(_ item: PhotosPickerItem) async {
        isLoading = true
        errorMessage = nil

        do {
            guard let data = try await item.loadTransferable(type: Data.self) else {
                throw PhotoLoadError.emptySelection
            }

            guard
                let previewImage = UIImage.downsample(
                    data: data,
                    maxDimension: AppConstants.Image.previewMaxDimension
                ),
                let analysisImage = UIImage.downsample(
                    data: data,
                    maxDimension: AppConstants.Image.analysisMaxDimension
                )
            else {
                throw PhotoLoadError.invalidImageData
            }

            let extractedPalette = try await extractionService.extractPalette(from: analysisImage)
            let readablePairs = contrastService.makeReadablePairs(from: extractedPalette)

            guard !Task.isCancelled else { return }

            withAnimation(.easeInOut(duration: AppConstants.Animation.imageCrossfade)) {
                self.previewImage = previewImage
            }

            withAnimation(AppTheme.Motion.cardSpring) {
                paletteColors = extractedPalette
                self.readablePairs = readablePairs
                animationSeed += 1
            }

            isLoading = false
            HapticService.shared.success()
            showToast(message: "Palette ready", systemImage: "sparkles")
        } catch {
            guard !Task.isCancelled else { return }
            isLoading = false
            errorMessage = PhotoLoadError.message(for: error)
            HapticService.shared.error()
        }
    }

    private func showToast(message: String, systemImage: String) {
        toastTask?.cancel()

        withAnimation(AppTheme.Motion.fade) {
            toast = ToastState(message: message, systemImage: systemImage)
        }

        toastTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(1350))
            guard !Task.isCancelled else { return }

            await MainActor.run {
                withAnimation(AppTheme.Motion.fade) {
                    self?.toast = nil
                }
                self?.lastCopiedHex = nil
            }
        }
    }
}

private enum PhotoLoadError: LocalizedError {
    case emptySelection
    case invalidImageData

    static func message(for error: Error) -> String {
        if let photoLoadError = error as? PhotoLoadError {
            return photoLoadError.errorDescription ?? "Something went wrong."
        }

        return "We could not read that image. Try a different photo."
    }

    var errorDescription: String? {
        switch self {
        case .emptySelection:
            return "No image was selected."
        case .invalidImageData:
            return "That photo could not be processed on this device."
        }
    }
}
