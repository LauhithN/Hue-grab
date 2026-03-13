import SwiftUI

struct LegalDocumentSheetView: View {
    let document: LegalDocument

    @Environment(\.dismiss) private var dismiss
    private let content: LegalDocumentContent

    init(document: LegalDocument) {
        self.document = document
        content = LegalDocumentLoader.content(for: document)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                legalBackground
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: AppConstants.Spacing.large) {
                        heroCard

                        if !content.introParagraphs.isEmpty {
                            introCard
                        }

                        ForEach(content.sections) { section in
                            sectionCard(section)
                        }
                    }
                    .padding(.horizontal, AppConstants.Spacing.large)
                    .padding(.top, AppConstants.Spacing.large)
                    .padding(.bottom, AppConstants.Spacing.xLarge)
                    .textSelection(.enabled)
                }
            }
            .navigationTitle(content.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

#Preview {
    LegalDocumentSheetView(document: .privacyPolicy)
}

private extension LegalDocumentSheetView {
    var accentColor: Color {
        switch document {
        case .privacyPolicy:
            return Color(red: 0.14, green: 0.51, blue: 0.51)
        case .termsOfUse:
            return Color(red: 0.72, green: 0.49, blue: 0.16)
        }
    }

    var accentGlow: Color {
        switch document {
        case .privacyPolicy:
            return Color(red: 0.66, green: 0.85, blue: 0.84)
        case .termsOfUse:
            return Color(red: 0.96, green: 0.83, blue: 0.63)
        }
    }

    var iconName: String {
        switch document {
        case .privacyPolicy:
            return "hand.raised.fill"
        case .termsOfUse:
            return "checklist.checked"
        }
    }

    var summaryLine: String {
        switch document {
        case .privacyPolicy:
            return "A plain-language view of how Hue Grab handles photos, sharing, clipboard actions, and local-only processing."
        case .termsOfUse:
            return "A readable summary of the app license, acceptable use rules, legal disclaimers, and your responsibilities."
        }
    }

    var legalBackground: some View {
        ZStack {
            LinearGradient(
                colors: [
                    accentGlow.opacity(0.28),
                    Color(red: 0.96, green: 0.97, blue: 0.99),
                    Color.white
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(accentGlow.opacity(0.34))
                .frame(width: 260, height: 260)
                .offset(x: -120, y: -260)
                .blur(radius: 30)

            Circle()
                .fill(accentColor.opacity(0.12))
                .frame(width: 220, height: 220)
                .offset(x: 140, y: -80)
                .blur(radius: 22)
        }
    }

    var heroCard: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.medium) {
            HStack(alignment: .top, spacing: AppConstants.Spacing.medium) {
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [accentColor, accentGlow],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    Image(systemName: iconName)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(Color.white)
                }
                .frame(width: 54, height: 54)
                .shadow(color: accentColor.opacity(0.22), radius: 14, x: 0, y: 8)

                VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
                    Text(content.title)
                        .font(.system(.title2, design: .rounded).weight(.bold))
                        .foregroundStyle(AppConstants.Colors.primaryText)

                    Text(summaryLine)
                        .font(.system(.subheadline, design: .rounded).weight(.medium))
                        .foregroundStyle(AppConstants.Colors.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)

                    if let effectiveDate = content.effectiveDate {
                        Text("Effective \(effectiveDate)")
                            .font(.system(.footnote, design: .rounded).weight(.semibold))
                            .foregroundStyle(accentColor)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(accentGlow.opacity(0.28), in: Capsule())
                    }
                }
            }
        }
        .padding(AppConstants.Spacing.large)
        .background(cardSurface)
        .overlay(cardBorder)
        .shadow(color: Color.black.opacity(0.05), radius: 18, x: 0, y: 10)
    }

    var introCard: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.medium) {
            Text("Overview")
                .font(.system(.headline, design: .rounded).weight(.semibold))
                .foregroundStyle(accentColor)

            VStack(alignment: .leading, spacing: AppConstants.Spacing.medium) {
                ForEach(content.introParagraphs, id: \.self) { paragraph in
                    paragraphText(paragraph)
                }
            }
        }
        .padding(AppConstants.Spacing.large)
        .background(cardSurface)
        .overlay(cardBorder)
    }

    func sectionCard(_ section: LegalDocumentSection) -> some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.medium) {
            Text(section.title)
                .font(.system(.title3, design: .rounded).weight(.bold))
                .foregroundStyle(AppConstants.Colors.primaryText)

            VStack(alignment: .leading, spacing: AppConstants.Spacing.large) {
                ForEach(Array(section.items.enumerated()), id: \.element.id) { index, item in
                    VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
                        if let title = item.title {
                            Text(title)
                                .font(.system(.headline, design: .rounded).weight(.semibold))
                                .foregroundStyle(accentColor)
                        }

                        ForEach(item.paragraphs, id: \.self) { paragraph in
                            paragraphText(paragraph)
                        }

                        if !item.bullets.isEmpty {
                            VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
                                ForEach(item.bullets, id: \.self) { bullet in
                                    bulletRow(bullet)
                                }
                            }
                            .padding(.top, 2)
                        }
                    }

                    if index < section.items.count - 1 {
                        Divider()
                            .overlay(Color.black.opacity(0.06))
                    }
                }
            }
        }
        .padding(AppConstants.Spacing.large)
        .background(cardSurface)
        .overlay(cardBorder)
    }

    func paragraphText(_ paragraph: String) -> some View {
        Text(paragraph)
            .font(.system(.body, design: .rounded))
            .foregroundStyle(AppConstants.Colors.primaryText)
            .lineSpacing(5)
            .fixedSize(horizontal: false, vertical: true)
    }

    func bulletRow(_ text: String) -> some View {
        HStack(alignment: .top, spacing: AppConstants.Spacing.small) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(accentColor)
                .padding(.top, 4)

            Text(text)
                .font(.system(.body, design: .rounded))
                .foregroundStyle(AppConstants.Colors.primaryText)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    var cardSurface: some ShapeStyle {
        Color.white.opacity(0.84)
    }

    var cardBorder: some View {
        RoundedRectangle(cornerRadius: AppConstants.CornerRadius.card, style: .continuous)
            .strokeBorder(Color.white.opacity(0.72))
    }
}
