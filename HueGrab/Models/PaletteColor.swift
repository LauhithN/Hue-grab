import SwiftUI
import UIKit

struct PaletteColor: Identifiable, Hashable, Sendable {
    let id: UUID
    let red: Double
    let green: Double
    let blue: Double

    init(id: UUID = UUID(), red: Double, green: Double, blue: Double) {
        self.id = id
        self.red = red.clamped(to: 0...1)
        self.green = green.clamped(to: 0...1)
        self.blue = blue.clamped(to: 0...1)
    }

    init(uiColor: UIColor) {
        let components = uiColor.rgbComponents
        self.init(
            red: components.red,
            green: components.green,
            blue: components.blue
        )
    }

    var color: Color {
        Color(red: red, green: green, blue: blue)
    }

    var uiColor: UIColor {
        UIColor(red: red, green: green, blue: blue, alpha: 1)
    }

    var rgbValues: (red: Int, green: Int, blue: Int) {
        (
            Int((red * 255).rounded()),
            Int((green * 255).rounded()),
            Int((blue * 255).rounded())
        )
    }

    var rgbDisplayValue: String {
        let values = rgbValues
        return "\(values.red), \(values.green), \(values.blue)"
    }

    var hex: String {
        uiColor.hexString
    }

    var luminance: Double {
        uiColor.relativeLuminance
    }

    var hue: Double {
        uiColor.hsbComponents.hue
    }

    var saturation: Double {
        uiColor.hsbComponents.saturation
    }

    func adjustedBrightness(_ amount: Double) -> PaletteColor {
        let hsb = uiColor.hsbComponents
        let adjusted = UIColor(
            hue: hsb.hue,
            saturation: hsb.saturation,
            brightness: (hsb.brightness + amount).clamped(to: 0.14...0.96),
            alpha: 1
        )
        return PaletteColor(uiColor: adjusted)
    }

    func distance(to other: PaletteColor) -> Double {
        let r = red - other.red
        let g = green - other.green
        let b = blue - other.blue
        return sqrt((r * r * 0.3) + (g * g * 0.59) + (b * b * 0.11))
    }
}

extension PaletteColor {
    static let white = PaletteColor(red: 1, green: 1, blue: 1)
    static let black = PaletteColor(red: 0, green: 0, blue: 0)
}

private extension Double {
    func clamped(to range: ClosedRange<Double>) -> Double {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
