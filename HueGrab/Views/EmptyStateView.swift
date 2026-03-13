import SwiftUI

struct EmptyStateView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.large) {
            VStack(alignment: .leading, spacing: 12) {
                Image(systemName: "sparkles.rectangle.stack.fill")
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color(red: 0.33, green: 0.54, blue: 0.93),
                                Color(red: 0.93, green: 0.47, blue: 0.45)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                Text("Turn any photo into instant palette decisions.")
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .foregroundStyle(AppConstants.Colors.primaryText)

                Text("Select an image to extract five useful colors, contrast-safe text combos, and share-ready swatches.")
                    .font(.system(.body, design: .rounded).weight(.medium))
                    .foregroundStyle(AppConstants.Colors.secondaryText)
            }

            HStack(spacing: 10) {
                mockSwatch(color: Color(red: 0.95, green: 0.72, blue: 0.37))
                mockSwatch(color: Color(red: 0.27, green: 0.45, blue: 0.91))
                mockSwatch(color: Color(red: 0.16, green: 0.72, blue: 0.56))
                mockSwatch(color: Color(red: 0.88, green: 0.41, blue: 0.48))
                mockSwatch(color: Color(red: 0.19, green: 0.22, blue: 0.31))
            }

            HStack(spacing: 10) {
                Image(systemName: "iphone.gen3")
                    .font(.system(size: 15, weight: .semibold))
                Text("On-device only. No accounts, no uploads, no clutter.")
                    .font(.system(.footnote, design: .rounded).weight(.semibold))
            }
            .foregroundStyle(AppConstants.Colors.secondaryText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        .background(
            LinearGradient(
                colors: [
                    Color.white.opacity(0.94),
                    Color(red: 0.96, green: 0.97, blue: 0.99)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }

    private func mockSwatch(color: Color) -> some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(color)
            .frame(height: 56)
            .overlay(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color.white.opacity(0.24))
                    .frame(width: 34, height: 10)
                    .padding(10)
            }
    }
}

#Preview("Empty State") {
    EmptyStateView()
        .frame(height: 300)
        .padding()
}
