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
        static let hero: CGFloat = AppTheme.Radius.hero
        static let card: CGFloat = AppTheme.Radius.card
    }

    enum Spacing {
        static let xSmall: CGFloat = AppTheme.Spacing.xSmall
        static let small: CGFloat = AppTheme.Spacing.small
        static let medium: CGFloat = AppTheme.Spacing.medium
        static let large: CGFloat = AppTheme.Spacing.large
        static let xLarge: CGFloat = AppTheme.Spacing.xLarge
        static let xxLarge: CGFloat = AppTheme.Spacing.xxLarge
    }

    enum Shadow {
        static let radius: CGFloat = AppTheme.Shadow.radius
        static let y: CGFloat = AppTheme.Shadow.y
    }

    enum Animation {
        static let imageCrossfade = 0.26
    }

    enum Copy {
        static let shareCaption = "Made with Hue Grab - extract beautiful, readable colors from any photo."
    }

    enum Colors {
        static let primaryText = AppTheme.Colors.ink
        static let secondaryText = AppTheme.Colors.inkMuted
        static let cardBackground = AppTheme.Colors.surface
        static let success = AppTheme.Colors.success
        static let failure = AppTheme.Colors.failure
    }
}
