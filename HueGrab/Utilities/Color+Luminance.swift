import UIKit

extension UIColor {
    var relativeLuminance: Double {
        let components = rgbComponents
        let red = linearized(components.red)
        let green = linearized(components.green)
        let blue = linearized(components.blue)
        return (0.2126 * red) + (0.7152 * green) + (0.0722 * blue)
    }

    func contrastRatio(with other: UIColor) -> Double {
        let lighter = max(relativeLuminance, other.relativeLuminance)
        let darker = min(relativeLuminance, other.relativeLuminance)
        return (lighter + 0.05) / (darker + 0.05)
    }

    private func linearized(_ component: Double) -> Double {
        if component <= 0.03928 {
            return component / 12.92
        }

        return pow((component + 0.055) / 1.055, 2.4)
    }
}
