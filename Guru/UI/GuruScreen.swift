import SwiftUI

/// The one screen. Like a search page: before the first question only the logo and the box, in the middle. After it they glide to the
/// top and shrink, and the answers come in below.
struct GuruScreen: View {
    let model: GuruModel
    @State private var info: Info?
    /// how far the page is scrolled
    @State private var scrolled: CGFloat = 0
    @Environment(\.palette) private var palette

    private var t: Strings { .of(model.settings.lang) }

    var body: some View {
        let state = model.state
        GeometryReader { area in
            ScrollView {
                VStack(spacing: 0) {
                    Color.clear.frame(height: state.asked ? 8 : max(16, (area.size.height - Self.headHeight) / 2))
                    ZStack(alignment: .trailing) {
                        Logo(small: state.asked, action: model.reset).frame(maxWidth: .infinity)
                        if let slug = state.slug { share(slug, state.question) }
                    }
                    QuestionBox(model: model, t: t, info: $info).padding(.top, state.asked ? 12 : 28)
                    if let note = state.note {
                        Text(text(of: note)).font(.subheadline).foregroundStyle(palette.muted).multilineTextAlignment(.center).padding(.top, 14)
                    }
                    VStack(spacing: 12) {
                        ForEach(Array(state.cards.enumerated()), id: \.element.teacher) { index, card in
                            AnswerCard(card: card, index: index, lang: model.settings.lang, t: t)
                        }
                    }
                    .id(state.question)
                    .padding(.top, 20)
                    .padding(.bottom, 32)
                }
                .frame(maxWidth: 840)
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity)
                .animation(.glide, value: state.asked)
                .onGeometryChange(for: CGFloat.self) { -$0.frame(in: .scrollView).minY } action: { scrolled = $0 }
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.basedOnSize)
            // the answers scroll under the status bar: this keeps its text readable
            .overlay(alignment: .top) {
                Color.clear.frame(height: 0).background(palette.page.opacity(0.9), ignoresSafeAreaEdges: .top).opacity(min(1, max(0, scrolled / 24)))
            }
        }
        .background { PageBackground() }
        .foregroundStyle(palette.text)
        .sheet(item: $info) { info in
            InfoSheet(title: info == .policy ? t.policyBtn : t.disclaimerBtn, sections: info == .policy ? t.policy : t.disclaimer, close: t.close)
                .environment(\.palette, palette)
                .preferredColorScheme(model.settings.dark ? .dark : .light)
        }
        .onChange(of: state.note) { _, note in
            if let note { AccessibilityNotification.Announcement(text(of: note)).post() }
        }
    }

    /// The logo, the gap and the box before the first question.
    private static let headHeight: CGFloat = 164

    private func text(of note: Note) -> String {
        switch note {
        case .noTeacher: t.none
        case .tooMany: t.tooMany
        case .wrong: t.wrong
        case let .text(text): text
        }
    }

    /// The site shows a question's address in the address bar; an app has none, so it is shared from here.
    private func share(_ slug: String, _ question: String) -> some View {
        ShareLink(item: Api.shareURL(slug), subject: Text(verbatim: question)) {
            Icon("share-2").foregroundStyle(palette.muted).frame(width: 44, height: 44).contentShape(.circle)
        }
        .accessibilityLabel(t.share)
    }
}

enum Info: Identifiable {
    case policy, disclaimer
    var id: Self { self }
}
