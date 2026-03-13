import SwiftUI

struct ColorChipView: View {
    let color: PaletteColor
    let isCopied: Bool
    let index: Int
    let animationSeed: Int
    let onCopy: () -> Void
    let onDetails: () -> Void

    @State private var isVisible = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(color.color)
                .frame(height: 84)
                .overlay(alignment: .topTrailing) {
                    Button(action: onDetails) {
                        Image(systemName: "info.circle.fill")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(Color.white.opacity(0.96))
                            .padding(10)
                    }
                    .buttonStyle(.plain)
                }
                .overlay(alignment: .bottomLeading) {
                    Text(color.saturation > 0.14 ? "Accent" : "Neutral")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.95))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(Color.black.opacity(0.18), in: Capsule())
                        .padding(10)
                }

            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(color.hex)
                        .font(.system(.headline, design: .rounded).weight(.bold))
                        .foregroundStyle(AppConstants.Colors.primaryText)

                    Text("RGB \(color.rgbDisplayValue)")
                        .font(.system(.caption, design: .rounded).weight(.medium))
                        .foregroundStyle(AppConstants.Colors.secondaryText)
                }

                Spacer()

                Image(systemName: isCopied ? "checkmark.circle.fill" : "doc.on.doc")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(isCopied ? AppConstants.Colors.success : AppConstants.Colors.secondaryText)
            }
        }
        .padding(12)
        .background(AppConstants.Colors.cardBackground, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(Color.white.opacity(0.22))
        )
        .shadow(
            color: Color.black.opacity(0.06),
            radius: AppConstants.Shadow.radius,
            x: 0,
            y: AppConstants.Shadow.y
        )
        .opacity(isVisible ? 1 : 0)
        .offset(y: isVisible ? 0 : 14)
        .scaleEffect(isVisible ? 1 : 0.96)
        .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .onTapGesture(perform: onCopy)
        .task(id: animationSeed) {
            isVisible = false
            withAnimation(.spring(response: 0.44, dampingFraction: 0.84).delay(Double(index) * 0.06)) {
                isVisible = true
            }
        }
    }
}

#Preview("Color Chip") {
    ColorChipView(
        color: PaletteColor(red: 0.2, green: 0.55, blue: 0.84),
        isCopied: true,
        index: 0,
        animationSeed: 1,
        onCopy: {},
        onDetails: {}
    )
    .padding()
}
