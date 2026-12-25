import SwiftUI

/// One card, the same for every teacher and for the screener. The heading follows the app's language. Cards rise in one after the other.
struct AnswerCard: View {
    let card: Card
    let index: Int
    let lang: Lang
    let t: Strings
    @State private var shown = false
    @Environment(\.palette) private var palette
    @Environment(\.accessibilityReduceMotion) private var still

    var body: some View {
        let title = card.teacher?.title(lang) ?? "Screener"
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Dot(color: palette.rings[index % palette.rings.count], waiting: card.status == .waiting && !still)
                Text(verbatim: title).fontWeight(.semibold)
                if let teacher = card.teacher { Text(verbatim: "· \(teacher.tradition(lang))").foregroundStyle(palette.muted).lineLimit(1) }
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            content(title).id(card.status).transition(.opacity)
        }
        .lineSpacing(3)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(palette.surface)
        .clipShape(.rect(cornerRadius: 26)) // also while it grows with its text
        .animation(.easeInOut(duration: 0.35), value: card.status)
        .opacity(shown ? 1 : 0)
        .offset(y: shown || still ? 0 : 12)
        .onAppear { withAnimation(.glide.delay(Double(index) * 0.06)) { shown = true } }
    }

    @ViewBuilder
    private func content(_ title: String) -> some View {
        switch card.status {
        case .waiting: Text(verbatim: t.thinking).italic().foregroundStyle(palette.muted)
        case .failed: Text(verbatim: t.failed).foregroundStyle(palette.error)
        case .declined: Text(verbatim: (card.text.isEmpty ? t.decline : card.text).replacingOccurrences(of: "{title}", with: title))
        case .answer:
            if card.teacher == nil {
                Text(verbatim: card.text)
            } else {
                Answer(text: card.text, lang: lang)
            }
        }
    }
}

private struct Answer: View {
    let text: String
    let lang: Lang
    @Environment(\.palette) private var palette

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(Array(parseAnswer(text, lang).enumerated()), id: \.offset) { _, paragraph in Text(styled(paragraph)) }
        }
        .tint(palette.link)
        .textSelection(.enabled)
    }

    private func styled(_ paragraph: [Span]) -> AttributedString {
        paragraph.reduce(into: AttributedString()) { out, span in
            var piece = AttributedString(span.text)
            var look: InlinePresentationIntent = []
            if span.bold { look.insert(.stronglyEmphasized) }
            if span.italic { look.insert(.emphasized) }
            if let url = span.url {
                piece.link = URL(string: url)
                piece.underlineStyle = .single
                look.insert(.stronglyEmphasized)
            }
            if !look.isEmpty { piece.inlinePresentationIntent = look }
            out += piece
        }
    }
}

/// The card's colour as a small glowing dot; it breathes while the teacher thinks.
private struct Dot: View {
    let color: Color
    let waiting: Bool

    var body: some View {
        let dot = Circle().fill(color).frame(width: 10, height: 10).background { Circle().fill(color.opacity(0.25)).padding(-3) }.padding(3)
        if waiting {
            dot.phaseAnimator([1.0, 0.3]) { dot, phase in dot.opacity(phase).scaleEffect(0.57 + 0.43 * phase) } animation: { _ in .easeInOut(duration: 0.7) }
        } else {
            dot
        }
    }
}
