import Foundation

enum LegalDocument: String, Identifiable {
    case privacyPolicy = "PrivacyPolicy"
    case termsOfUse = "TermsOfUse"

    var id: String {
        rawValue
    }

    var title: String {
        switch self {
        case .privacyPolicy:
            return "Privacy Policy"
        case .termsOfUse:
            return "Terms of Use"
        }
    }

    var fileName: String {
        rawValue
    }

    var buttonTitle: String {
        switch self {
        case .privacyPolicy:
            return "Privacy Policy"
        case .termsOfUse:
            return "Terms of Use"
        }
    }

    var buttonSystemImage: String {
        switch self {
        case .privacyPolicy:
            return "hand.raised"
        case .termsOfUse:
            return "doc.text"
        }
    }
}

struct LegalDocumentContent {
    let title: String
    let effectiveDate: String?
    let introParagraphs: [String]
    let sections: [LegalDocumentSection]
}

struct LegalDocumentSection: Identifiable {
    let id = UUID()
    let title: String
    let items: [LegalDocumentSectionItem]
}

struct LegalDocumentSectionItem: Identifiable {
    let id = UUID()
    let title: String?
    let paragraphs: [String]
    let bullets: [String]
}

enum LegalDocumentLoader {
    static func markdown(for document: LegalDocument) -> String {
        guard
            let url = Bundle.main.url(forResource: document.fileName, withExtension: "md"),
            let contents = try? String(contentsOf: url, encoding: .utf8)
        else {
            return """
            # \(document.title)

            This document is currently unavailable in this build.
            """
        }

        return contents
    }

    static func content(for document: LegalDocument) -> LegalDocumentContent {
        parse(markdown: markdown(for: document), fallbackTitle: document.title)
    }

    private static func parse(markdown: String, fallbackTitle: String) -> LegalDocumentContent {
        struct DraftItem {
            var title: String?
            var paragraphs: [String] = []
            var bullets: [String] = []
        }

        struct DraftSection {
            var title: String
            var items: [LegalDocumentSectionItem] = []
        }

        var title = fallbackTitle
        var effectiveDate: String?
        var introParagraphs: [String] = []
        var sections: [LegalDocumentSection] = []
        var currentSection: DraftSection?
        var currentItem: DraftItem?
        var paragraphLines: [String] = []
        var isInIntro = true

        func makeParagraph(from lines: [String]) -> String {
            lines
                .joined(separator: " ")
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }

        func flushParagraph() {
            let paragraph = makeParagraph(from: paragraphLines)
            paragraphLines.removeAll()

            guard !paragraph.isEmpty else { return }

            if isInIntro {
                introParagraphs.append(paragraph)
                return
            }

            if currentItem == nil {
                currentItem = DraftItem()
            }

            currentItem?.paragraphs.append(paragraph)
        }

        func flushItem() {
            flushParagraph()

            guard !isInIntro, let item = currentItem else { return }

            let sectionItem = LegalDocumentSectionItem(
                title: item.title,
                paragraphs: item.paragraphs,
                bullets: item.bullets
            )

            if !sectionItem.paragraphs.isEmpty || !sectionItem.bullets.isEmpty {
                currentSection?.items.append(sectionItem)
            }

            currentItem = nil
        }

        func flushSection() {
            flushItem()

            guard let section = currentSection else { return }

            sections.append(
                LegalDocumentSection(
                    title: section.title,
                    items: section.items
                )
            )
            currentSection = nil
        }

        for rawLine in markdown.components(separatedBy: .newlines) {
            let line = rawLine.trimmingCharacters(in: .whitespaces)

            if line.hasPrefix("# ") {
                title = String(line.dropFirst(2))
                continue
            }

            if line.lowercased().hasPrefix("effective date:") {
                effectiveDate = line
                    .replacingOccurrences(of: "Effective date:", with: "")
                    .trimmingCharacters(in: .whitespaces)
                continue
            }

            if line.hasPrefix("## ") {
                flushSection()
                isInIntro = false
                currentSection = DraftSection(title: String(line.dropFirst(3)))
                continue
            }

            if line.hasPrefix("### ") {
                flushItem()
                currentItem = DraftItem(title: String(line.dropFirst(4)))
                continue
            }

            if line.hasPrefix("- ") {
                flushParagraph()

                if currentItem == nil {
                    currentItem = DraftItem()
                }

                currentItem?.bullets.append(String(line.dropFirst(2)))
                continue
            }

            if line.isEmpty {
                flushParagraph()
                continue
            }

            paragraphLines.append(line)
        }

        flushSection()

        return LegalDocumentContent(
            title: title,
            effectiveDate: effectiveDate,
            introParagraphs: introParagraphs,
            sections: sections
        )
    }
}
