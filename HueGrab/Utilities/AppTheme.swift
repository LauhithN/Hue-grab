import SwiftUI

enum AppTheme {
    enum Spacing {
        static let xxSmall: CGFloat = 6
        static let xSmall: CGFloat = 10
        static let small: CGFloat = 14
        static let medium: CGFloat = 18
        static let large: CGFloat = 24
        static let xLarge: CGFloat = 32
        static let xxLarge: CGFloat = 40
    }

    enum Radius {
        static let small: CGFloat = 18
        static let medium: CGFloat = 24
        static let card: CGFloat = 28
        static let hero: CGFloat = 34
        static let pill: CGFloat = 20
    }

    enum Colors {
        static let ink = Color(red: 0.08, green: 0.11, blue: 0.17)
        static let inkMuted = Color(red: 0.28, green: 0.33, blue: 0.42)
        static let inkSoft = Color(red: 0.44, green: 0.49, blue: 0.58)

        static let surface = Color.white.opacity(0.78)
        static let surfaceElevated = Color.white.opacity(0.9)
        static let surfaceStroke = Color.white.opacity(0.7)
        static let surfaceStrokeStrong = Color.white.opacity(0.92)
        static let shadow = Color.black.opacity(0.1)

        static let accentBlue = Color(red: 0.27, green: 0.48, blue: 0.95)
        static let accentMint = Color(red: 0.2, green: 0.77, blue: 0.62)
        static let accentCoral = Color(red: 0.95, green: 0.48, blue: 0.49)
        static let accentGold = Color(red: 0.94, green: 0.75, blue: 0.38)

        static let success = Color(red: 0.12, green: 0.58, blue: 0.31)
        static let failure = Color(red: 0.78, green: 0.28, blue: 0.28)
        static let info = Color(red: 0.32, green: 0.44, blue: 0.88)
    }

    enum Gradients {
        static let heroButton = LinearGradient(
            colors: [
                AppTheme.Colors.accentBlue,
                AppTheme.Colors.accentMint,
                AppTheme.Colors.accentGold
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let heroGlow = LinearGradient(
            colors: [
                Color.white.opacity(0.9),
                Color(red: 0.93, green: 0.96, blue: 1.0),
                Color(red: 0.97, green: 0.98, blue: 1.0)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let cardSurface = LinearGradient(
            colors: [
                Color.white.opacity(0.88),
                Color(red: 0.97, green: 0.98, blue: 1.0).opacity(0.96)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let darkOverlay = LinearGradient(
            colors: [
                Color.black.opacity(0.02),
                Color.black.opacity(0.12),
                Color.black.opacity(0.46)
            ],
            startPoint: .top,
            endPoint: .bottom
        )

        static let toast = LinearGradient(
            colors: [
                Color(red: 0.16, green: 0.2, blue: 0.3),
                Color(red: 0.1, green: 0.13, blue: 0.22)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    enum Shadow {
        static let radius: CGFloat = 24
        static let y: CGFloat = 16
        static let lightRadius: CGFloat = 14
        static let lightY: CGFloat = 8
    }

    enum Motion {
        static let cardSpring = Animation.spring(response: 0.52, dampingFraction: 0.84)
        static let quickSpring = Animation.spring(response: 0.34, dampingFraction: 0.82)
        static let fade = Animation.easeInOut(duration: 0.24)
        static let orbDrift = Animation.easeInOut(duration: 13).repeatForever(autoreverses: true)
    }
}

struct StudioPressableButtonStyle: ButtonStyle {
    var scale: CGFloat = 0.985

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .brightness(configuration.isPressed ? -0.03 : 0)
            .animation(.easeOut(duration: 0.16), value: configuration.isPressed)
    }
}
