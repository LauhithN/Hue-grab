import Foundation
import UIKit

struct ContrastService {
    func makeReadablePairs(from colors: [PaletteColor]) -> [ReadablePair] {
        colors.map { readablePair(for: $0) }
    }

    func readablePair(for background: PaletteColor) -> ReadablePair {
        let blackRatio = background.uiColor.contrastRatio(with: UIColor.black)
        let whiteRatio = background.uiColor.contrastRatio(with: UIColor.white)

        let foreground: PaletteColor
        let selectedRatio: Double

        if whiteRatio >= blackRatio {
            foreground = .white
            selectedRatio = whiteRatio
        } else {
            foreground = .black
            selectedRatio = blackRatio
        }

        return ReadablePair(
            background: background,
            foreground: foreground,
            contrastRatio: selectedRatio,
            passesWCAG: selectedRatio >= AppConstants.Contrast.passThreshold
        )
    }
}
