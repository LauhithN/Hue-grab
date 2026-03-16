import SwiftUI

struct ReadablePairCardView: View {
    let pair: ReadablePair
    let index: Int
    let animationSeed: Int

    @State private var isVisible = false

    private var badgeColor: Color {
        pair.passesWCAG ? AppTheme.Colors.success : AppTheme.Colors.failure
    }

    private var guidanceText: String {
        pair.passesWCAG
        ? "Safe for normal-size UI text and most content labels."
        : "Use for larger text or decorative moments, not small body copy."
    }

    var body: some View {
        HStack(alignment: .top, spacing: AppTheme.Spacing.medium) {
            RoundedRectangle(cornerRadius: AppTheme.Radius.medium, style: .continuous)
                .fill(pair.background.color)
                .frame(width: 118, height: 136)
                .overlay {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Aa")
                            .font(.system(size: 34, weight: .heavy, design: .rounded))
                        Text("Headline")
                            .font(.system(.caption, design: .rounded).weight(.bold))
                        Text("Body")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(pair.foreground.color)
                }

            VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
                HStack(alignment: .top) {
                    Text(pair.passesWCAG ? "PASS" : "CAUTION")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(badgeColor)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(badgeColor.opacity(0.12), in: Capsule(style: .continuous))

                    Spacer()

                    Text(pair.contrastDisplayValue)
                        .font(.system(.headline, design: .rounded).weight(.bold))
                        .foregroundStyle(AppTheme.Colors.ink)
                }

                Text("Text \(pair.foreground.hex) on \(pair.background.hex)")
                    .font(.system(.headline, design: .rounded).weight(.bold))
                    .foregroundStyle(AppTheme.Colors.ink)
                    .fixedSize(horizontal: false, vertical: true)

                Text(guidanceText)
                    .font(.system(.footnote, design: .rounded).weight(.medium))
                    .foregroundStyle(AppTheme.Colors.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: AppTheme.Spacing.xSmall) {
                        detailPill("Text \(pair.foreground.hex)")
                        detailPill(pair.passesWCAG ? "Body-safe" : "Large text")
                    }

                    VStack(alignment: .leading, spacing: AppTheme.Spacing.xSmall) {
                        detailPill("Text \(pair.foreground.hex)")
                        detailPill(pair.passesWCAG ? "Body-safe" : "Large text")
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(AppTheme.Spacing.medium)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.Radius.card, style: .continuous)
                .fill(AppTheme.Gradients.cardSurface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.card, style: .continuous)
                .strokeBorder(Color.white.opacity(0.76))
        )
        .shadow(
            color: Color.black.opacity(0.07),
            radius: AppTheme.Shadow.lightRadius,
            x: 0,
            y: AppTheme.Shadow.lightY
        )
        .opacity(isVisible ? 1 : 0)
        .offset(y: isVisible ? 0 : 12)
        .task(id: animationSeed) {
            isVisible = false
            withAnimation(.easeInOut(duration: 0.3).delay(Double(index) * 0.05)) {
                isVisible = true
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "Readable pair. Text \(pair.foreground.hex) on \(pair.background.hex). Contrast \(pair.contrastDisplayValue). \(pair.passesWCAG ? "Passes" : "Does not pass") normal text guidance."
        )
    }

    private func detailPill(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 11, weight: .bold, design: .rounded))
            .foregroundStyle(AppTheme.Colors.ink)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(Color.white.opacity(0.74), in: Capsule(style: .continuous))
    }
}

#Preview("Readable Pair") {
    ReadablePairCardView(
        pair: ReadablePair(
            background: PaletteColor(red: 0.16, green: 0.52, blue: 0.75),
            foreground: .white,
            contrastRatio: 5.8,
            passesWCAG: true
        ),
        index: 0,
        animationSeed: 1
    )
    .padding()
}
