import Foundation

struct ReadablePair: Identifiable, Hashable, Sendable {
    let id: UUID
    let background: PaletteColor
    let foreground: PaletteColor
    let contrastRatio: Double
    let passesWCAG: Bool

    init(
        id: UUID = UUID(),
        background: PaletteColor,
        foreground: PaletteColor,
        contrastRatio: Double,
        passesWCAG: Bool
    ) {
        self.id = id
        self.background = background
        self.foreground = foreground
        self.contrastRatio = contrastRatio
        self.passesWCAG = passesWCAG
    }

    var badgeText: String {
        passesWCAG ? "PASS" : "FAIL"
    }

    var contrastDisplayValue: String {
        String(format: "%.1f:1", contrastRatio)
    }
}
