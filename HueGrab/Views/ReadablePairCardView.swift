import SwiftUI

struct ReadablePairCardView: View {
    let pair: ReadablePair
    let index: Int
    let animationSeed: Int

    @State private var isVisible = false

    var body: some View {
        HStack(spacing: AppConstants.Spacing.medium) {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(pair.background.color)
                .frame(width: 112, height: 112)
                .overlay {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Aa")
                            .font(.system(size: 34, weight: .heavy, design: .rounded))
                        Text("Readable")
                            .font(.system(.caption, design: .rounded).weight(.bold))
                    }
                    .foregroundStyle(pair.foreground.color)
                }

            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(pair.badgeText)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(pair.passesWCAG ? AppConstants.Colors.success : AppConstants.Colors.failure)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            (pair.passesWCAG ? AppConstants.Colors.success : AppConstants.Colors.failure)
                                .opacity(0.12),
                            in: Capsule()
                        )

                    Spacer()

                    Text(pair.contrastDisplayValue)
                        .font(.system(.subheadline, design: .rounded).weight(.bold))
                        .foregroundStyle(AppConstants.Colors.primaryText)
                }

                Text("Text \(pair.foreground.hex)")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(AppConstants.Colors.primaryText)

                Text("on \(pair.background.hex)")
                    .font(.system(.subheadline, design: .rounded).weight(.medium))
                    .foregroundStyle(AppConstants.Colors.secondaryText)

                Spacer()

                Text(pair.passesWCAG ? "Safe for normal-size UI text." : "Best available option, but contrast falls short.")
                    .font(.system(.caption, design: .rounded).weight(.medium))
                    .foregroundStyle(AppConstants.Colors.secondaryText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(14)
        .background(AppConstants.Colors.cardBackground, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(Color.white.opacity(0.22))
        )
        .shadow(
            color: Color.black.opacity(0.06),
            radius: AppConstants.Shadow.radius,
            x: 0,
            y: AppConstants.Shadow.y
        )
        .opacity(isVisible ? 1 : 0)
        .offset(y: isVisible ? 0 : 12)
        .task(id: animationSeed) {
            isVisible = false
            withAnimation(.easeInOut(duration: 0.32).delay(Double(index) * 0.05)) {
                isVisible = true
            }
        }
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
