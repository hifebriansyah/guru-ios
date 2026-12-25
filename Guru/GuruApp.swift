import SwiftUI

@main
struct GuruApp: App {
    var body: some Scene {
        WindowGroup { Root() }
    }
}

private struct Root: View {
    @State private var model = GuruModel()
    /// iOS keeps these when it closes the app in the background: the question is then shown again, from what is saved.
    @SceneStorage("slug") private var slug = ""
    @SceneStorage("draft") private var draft = ""

    var body: some View {
        GuruScreen(model: model)
            .environment(\.palette, model.settings.dark ? .dark : .light)
            .preferredColorScheme(model.settings.dark ? .dark : .light)
            .onAppear {
                model.draft = draft
                if !slug.isEmpty { model.open(slug) }
            }
            .onChange(of: model.draft) { draft = model.draft }
            .onChange(of: model.state.slug) { slug = model.state.slug ?? "" }
    }
}
