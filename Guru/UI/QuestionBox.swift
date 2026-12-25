import SwiftUI

/// The question grows with its text, up to eight lines; then it scrolls. The keyboard's send key (or Return on a real keyboard) sends.
/// The settings icon sits inside on the right, then the send button.
struct QuestionBox: View {
    let model: GuruModel
    let t: Strings
    @Binding var info: Info?
    @State private var menu = false
    /// what was tapped in the menu: it opens when the menu is gone, as iOS shows only one of them at a time
    @State private var next: Info?
    @FocusState private var focused: Bool
    @Environment(\.palette) private var palette

    var body: some View {
        HStack(alignment: .bottom, spacing: 2) {
            TextField(t.label, text: text, prompt: Text(verbatim: t.placeholder).foregroundStyle(palette.muted.opacity(0.7)), axis: .vertical)
                .lineLimit(1...8)
                .focused($focused)
                .submitLabel(.send)
                .onSubmit(submit)
                .tint(palette.button)
                .padding(.vertical, 11)
                .frame(minHeight: 44)
            IconButton(icon: "settings-2", label: t.settings) {
                focused = false
                menu = true
            }
            .popover(isPresented: $menu, arrowEdge: .top) {
                SettingsMenu(model: model, t: t) { info in
                    next = info
                    menu = false
                }
                .environment(\.palette, palette)
                .preferredColorScheme(model.settings.dark ? .dark : .light)
                .presentationCompactAdaptation(.popover)
                .onDisappear {
                    info = next ?? info
                    next = nil
                }
            }
            IconButton(icon: "arrow-up", label: t.ask, tint: .white, background: palette.button, action: submit)
                .disabled(model.state.busy || model.draft.allSatisfy(\.isWhitespace))
        }
        .padding(EdgeInsets(top: 4, leading: 22, bottom: 4, trailing: 4))
        .background(palette.surface, in: .rect(cornerRadius: 28))
        .contentShape(.rect)
        .onTapGesture { focused = true }
    }

    /// In a field of many lines Return is "submit" or types a line break, depending on the iOS version and the keyboard: both send.
    private var text: Binding<String> {
        Binding {
            model.draft
        } set: { new in
            if isReturn(new, after: model.draft) {
                submit()
            } else {
                model.draft = String(new.prefix(GuruModel.questionMax))
            }
        }
    }

    private func submit() {
        if model.state.busy || model.draft.allSatisfy(\.isWhitespace) { return }
        focused = false
        model.submit()
    }
}

/// One line break more than before and nothing else: that is the Return key, not a paste.
func isReturn(_ new: String, after old: String) -> Bool {
    guard new.count == old.count + 1 else { return false }
    let same = zip(new, old).prefix { $0 == $1 }.count
    let at = new.index(new.startIndex, offsetBy: same)
    return new[at] == "\n" && new[new.index(after: at)...] == old.dropFirst(same)
}
