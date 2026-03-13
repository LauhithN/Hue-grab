import SwiftUI

struct CopyToastView: View {
    let message: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 17, weight: .semibold))
            Text(message)
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
        }
        .foregroundStyle(Color.white)
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(
            Color.black.opacity(0.74),
            in: Capsule()
        )
        .shadow(color: Color.black.opacity(0.18), radius: 16, x: 0, y: 8)
    }
}

#Preview("Toast") {
    ZStack {
        Color.gray.opacity(0.2).ignoresSafeArea()
        CopyToastView(message: "Copied #A1B2C3")
    }
}
