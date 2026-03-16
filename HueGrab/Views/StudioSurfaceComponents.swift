import SwiftUI

struct StudioCard<Content: View>: View {
    let padding: CGFloat
    @ViewBuilder let content: () -> Content

    init(
        padding: CGFloat = AppTheme.Spacing.large,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.padding = padding
        self.content = content
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: AppTheme.Radius.card, style: .continuous)

        VStack(alignment: .leading, spacing: AppTheme.Spacing.large, content: content)
            .padding(padding)
            .background(shape.fill(AppTheme.Gradients.cardSurface))
            .background(.ultraThinMaterial, in: shape)
            .overlay(
                shape.strokeBorder(AppTheme.Colors.surfaceStroke, lineWidth: 1)
            )
            .shadow(
                color: AppTheme.Colors.shadow,
                radius: AppTheme.Shadow.radius,
                x: 0,
                y: AppTheme.Shadow.y
            )
    }
}

struct StudioSectionHeader: View {
    let eyebrow: String?
    let title: String
    let subtitle: String

    init(eyebrow: String? = nil, title: String, subtitle: String) {
        self.eyebrow = eyebrow
        self.title = title
        self.subtitle = subtitle
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xSmall) {
            if let eyebrow {
                Text(eyebrow.uppercased())
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .tracking(1.1)
                    .foregroundStyle(AppTheme.Colors.accentBlue)
            }

            Text(title)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .fontWidth(.compressed)
                .foregroundStyle(AppTheme.Colors.ink)

            Text(subtitle)
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(AppTheme.Colors.inkMuted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct StudioMetricPill: View {
    let title: String
    let systemImage: String

    var body: some View {
        Label {
            Text(title)
                .font(.system(.footnote, design: .rounded).weight(.semibold))
                .lineLimit(1)
        } icon: {
            Image(systemName: systemImage)
                .font(.system(size: 13, weight: .bold))
        }
        .foregroundStyle(AppTheme.Colors.ink)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            Capsule(style: .continuous)
                .fill(Color.white.opacity(0.7))
        )
        .overlay(
            Capsule(style: .continuous)
                .strokeBorder(Color.white.opacity(0.9))
        )
    }
}

struct StudioBadge: View {
    let title: String
    let systemImage: String
    var tint: Color = AppTheme.Colors.accentBlue

    var body: some View {
        Label(title, systemImage: systemImage)
            .font(.system(size: 12, weight: .bold, design: .rounded))
            .foregroundStyle(tint)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(tint.opacity(0.12), in: Capsule(style: .continuous))
    }
}

struct PaletteRibbonView: View {
    let colors: [PaletteColor]
    var height: CGFloat = 84
    var showsHex: Bool = true

    var body: some View {
        HStack(spacing: AppTheme.Spacing.xxSmall) {
            ForEach(colors.prefix(AppConstants.Palette.colorCount)) { color in
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(color.color)
                    .frame(maxWidth: .infinity)
                    .frame(height: height)
                    .overlay(alignment: .bottomLeading) {
                        if showsHex {
                            Text(color.hex)
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .foregroundStyle(overlayTextColor(for: color))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 8)
                        }
                    }
            }
        }
    }

    private func overlayTextColor(for color: PaletteColor) -> Color {
        color.luminance > 0.58 ? AppTheme.Colors.ink : Color.white.opacity(0.96)
    }
}

struct StudioActionTileLabel: View {
    enum Emphasis {
        case primary
        case secondary
    }

    let title: String
    let subtitle: String
    let systemImage: String
    let emphasis: Emphasis
    let isEnabled: Bool

    var body: some View {
        HStack(spacing: AppTheme.Spacing.small) {
            iconContainer

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(.headline, design: .rounded).weight(.bold))
                    .foregroundStyle(foregroundColor)

                Text(subtitle)
                    .font(.system(.footnote, design: .rounded).weight(.medium))
                    .foregroundStyle(subtitleColor)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: AppTheme.Spacing.small)

            Image(systemName: emphasis == .primary ? "arrow.up.right.circle.fill" : "chevron.right")
                .font(.system(size: emphasis == .primary ? 22 : 14, weight: .semibold))
                .foregroundStyle(accessoryColor)
        }
        .padding(.horizontal, AppTheme.Spacing.medium)
        .padding(.vertical, AppTheme.Spacing.medium)
        .frame(maxWidth: .infinity, minHeight: 72, alignment: .leading)
        .background(backgroundView)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.medium, style: .continuous)
                .strokeBorder(borderColor, lineWidth: 1)
        )
        .opacity(isEnabled ? 1 : 0.56)
    }

    private var backgroundView: some View {
        RoundedRectangle(cornerRadius: AppTheme.Radius.medium, style: .continuous)
            .fill(emphasis == .primary ? AnyShapeStyle(AppTheme.Gradients.heroButton) : AnyShapeStyle(Color.white.opacity(0.58)))
    }

    private var iconContainer: some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(iconBackgroundStyle)
            .frame(width: 48, height: 48)
            .overlay {
                Image(systemName: systemImage)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(emphasis == .primary ? Color.white : AppTheme.Colors.ink)
            }
    }

    private var iconBackgroundStyle: AnyShapeStyle {
        switch emphasis {
        case .primary:
            return AnyShapeStyle(Color.white.opacity(0.22))
        case .secondary:
            return AnyShapeStyle(Color.white.opacity(0.92))
        }
    }

    private var foregroundColor: Color {
        emphasis == .primary ? Color.white : AppTheme.Colors.ink
    }

    private var subtitleColor: Color {
        emphasis == .primary ? Color.white.opacity(0.86) : AppTheme.Colors.inkSoft
    }

    private var accessoryColor: Color {
        emphasis == .primary ? Color.white.opacity(0.94) : AppTheme.Colors.inkSoft
    }

    private var borderColor: Color {
        emphasis == .primary ? Color.white.opacity(0.28) : AppTheme.Colors.surfaceStrokeStrong
    }
}

struct StudioTrustBullet: View {
    let title: String
    let subtitle: String
    let systemImage: String

    var body: some View {
        HStack(alignment: .top, spacing: AppTheme.Spacing.small) {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.white.opacity(0.84))
                .frame(width: 36, height: 36)
                .overlay {
                    Image(systemName: systemImage)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(AppTheme.Colors.accentBlue)
                }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                    .foregroundStyle(AppTheme.Colors.ink)

                Text(subtitle)
                    .font(.system(.footnote, design: .rounded).weight(.medium))
                    .foregroundStyle(AppTheme.Colors.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
