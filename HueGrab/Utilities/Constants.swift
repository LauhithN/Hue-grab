import SwiftUI

enum AppConstants {
    enum Palette {
        static let colorCount = 5
        static let minimumDistance = 0.16
    }

    enum Contrast {
        static let passThreshold = 4.5
    }

    enum Image {
        static let previewMaxDimension: CGFloat = 1400
        static let analysisMaxDimension: CGFloat = 280
    }

    enum CornerRadius {
        static let hero: CGFloat = 24
        static let card: CGFloat = 20
    }

    enum Spacing {
        static let xSmall: CGFloat = 8
        static let small: CGFloat = 12
        static let medium: CGFloat = 16
        static let large: CGFloat = 24
        static let xLarge: CGFloat = 32
        static let xxLarge: CGFloat = 36
    }

    enum Shadow {
        static let radius: CGFloat = 18
        static let y: CGFloat = 12
    }

    enum Animation {
        static let imageCrossfade = 0.26
    }

    enum Copy {
        static let shareCaption = "Made with Hue Grab - extract beautiful, readable colors from any photo."
    }

    enum Colors {
        static let primaryText = Color(red: 0.11, green: 0.14, blue: 0.2)
        static let secondaryText = Color(red: 0.38, green: 0.42, blue: 0.49)
        static let cardBackground = Color.white.opacity(0.72)
        static let success = Color(red: 0.13, green: 0.6, blue: 0.3)
        static let failure = Color(red: 0.73, green: 0.26, blue: 0.25)
    }
}
