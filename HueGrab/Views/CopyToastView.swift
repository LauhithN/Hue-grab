import SwiftUI

struct CopyToastView: View {
    let message: String
    let systemImage: String

    var body: some View {
        HStack(spacing: AppTheme.Spacing.small) {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.white.opacity(0.16))
                .frame(width: 36, height: 36)
                .overlay {
                    Image(systemName: systemImage)
                        .font(.system(size: 16, weight: .bold))
                }

            Text(message)
                .font(.system(.subheadline, design: .rounded).weight(.bold))
        }
        .foregroundStyle(Color.white)
        .padding(.horizontal, AppTheme.Spacing.medium)
        .padding(.vertical, AppTheme.Spacing.small)
        .background(
            Capsule(style: .continuous)
                .fill(AppTheme.Gradients.toast)
        )
        .overlay(
            Capsule(style: .continuous)
                .strokeBorder(Color.white.opacity(0.18))
        )
        .shadow(color: Color.black.opacity(0.2), radius: 18, x: 0, y: 10)
    }
}

#Preview("Toast") {
    ZStack {
        Color.gray.opacity(0.2).ignoresSafeArea()
        CopyToastView(message: "Copied #A1B2C3", systemImage: "checkmark.circle.fill")
    }
}
