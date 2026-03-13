import SwiftUI

struct PhotoCardView: View {
    let image: UIImage?
    let isLoading: Bool
    let errorMessage: String?
    let paletteCount: Int

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: AppConstants.CornerRadius.hero, style: .continuous)
                .fill(AppConstants.Colors.cardBackground)

            Group {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .transition(.opacity)
                } else {
                    EmptyStateView()
                        .padding(AppConstants.Spacing.large)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()

            LinearGradient(
                colors: [
                    Color.black.opacity(0.04),
                    Color.black.opacity(0.0),
                    Color.black.opacity(0.28)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            if paletteCount > 0 && !isLoading {
                Text("\(paletteCount) colors ready")
                    .font(.system(.footnote, design: .rounded).weight(.bold))
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color.black.opacity(0.34), in: Capsule())
                    .padding(AppConstants.Spacing.large)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            if let errorMessage, !isLoading {
                VStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 22))
                    Text(errorMessage)
                        .font(.system(.footnote, design: .rounded).weight(.semibold))
                        .multilineTextAlignment(.center)
                }
                .foregroundStyle(Color.white)
                .padding(AppConstants.Spacing.large)
                .background(Color.black.opacity(0.44), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .padding(AppConstants.Spacing.large)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            }

            if isLoading {
                ZStack {
                    Color.black.opacity(0.14)

                    VStack(spacing: 12) {
                        ProgressView()
                            .tint(.white)
                            .scaleEffect(1.1)

                        Text("Extracting palette...")
                            .font(.system(.footnote, design: .rounded).weight(.semibold))
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 22)
                    .padding(.vertical, 18)
                    .background(Color.black.opacity(0.32), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .transition(.opacity)
            }
        }
        .frame(height: 310)
        .clipShape(RoundedRectangle(cornerRadius: AppConstants.CornerRadius.hero, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppConstants.CornerRadius.hero, style: .continuous)
                .strokeBorder(Color.white.opacity(0.42))
        )
        .shadow(
            color: Color.black.opacity(0.08),
            radius: AppConstants.Shadow.radius,
            x: 0,
            y: AppConstants.Shadow.y
        )
    }
}

#Preview("Photo Card") {
    PhotoCardView(
        image: UIImage(systemName: "photo"),
        isLoading: false,
        errorMessage: nil,
        paletteCount: 5
    )
    .padding()
}
