import SwiftUI
import UIKit

extension UIColor {
    var rgbComponents: (red: Double, green: Double, blue: Double) {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0

        if getRed(&red, green: &green, blue: &blue, alpha: &alpha) {
            return (Double(red), Double(green), Double(blue))
        }

        var white: CGFloat = 0
        if getWhite(&white, alpha: &alpha) {
            let value = Double(white)
            return (value, value, value)
        }

        return (0, 0, 0)
    }

    var hexString: String {
        let components = rgbComponents
        let red = Int((components.red * 255).rounded())
        let green = Int((components.green * 255).rounded())
        let blue = Int((components.blue * 255).rounded())
        return String(format: "#%02X%02X%02X", red, green, blue)
    }

    var hsbComponents: (hue: Double, saturation: Double, brightness: Double) {
        var hue: CGFloat = 0
        var saturation: CGFloat = 0
        var brightness: CGFloat = 0
        var alpha: CGFloat = 0

        getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha)
        return (Double(hue), Double(saturation), Double(brightness))
    }
}

extension Color {
    init(paletteColor: PaletteColor) {
        self.init(red: paletteColor.red, green: paletteColor.green, blue: paletteColor.blue)
    }
}
