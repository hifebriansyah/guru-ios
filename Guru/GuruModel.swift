import SwiftUI

@MainActor @Observable
final class GuruModel {
    static let questionMax = 500

    private(set) var settings = Settings.load()
    private(set) var state = AskState()
    var draft = ""

    /// The running requests: a new question (or going back) ends them all.
    private var tasks: [Task<Void, Never>] = []

    func submit() {
        let question = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        if question.isEmpty || state.busy { return }
        let teachers = settings.on
        stop()
        state = .start(question, teachers)
        if teachers.isEmpty { return }
        run {
            do {
                try await Api.ask(question, teachers) { line in
                    if !Task.isCancelled { self.state.take(line) }
                }
                if Task.isCancelled { return }
                self.state.settle()
            } catch {
                if Task.isCancelled { return }
                self.state.fail(Self.note(error))
            }
            self.state.busy = false
        }
    }

    /// Switches a teacher; a question that is on the screen follows: the card goes, or only that teacher is asked.
    func toggle(_ teacher: Teacher) {
        if settings.off.remove(teacher) == nil {
            settings.off.insert(teacher)
            state.remove(teacher)
        } else if state.asked, !state.question.isEmpty, !state.outOfScope, !state.has(teacher) {
            ask(also: teacher)
        }
        settings.save()
    }

    private func ask(also teacher: Teacher) {
        state.add(teacher)
        let question = state.question
        run {
            // when this fails, the card says so
            try? await Api.ask(question, [teacher]) { line in
                if !Task.isCancelled { self.state.take(line, added: teacher) }
            }
            if !Task.isCancelled { self.state.settle(only: teacher) }
        }
    }

    func setDark(_ dark: Bool) {
        settings.dark = dark
        settings.save()
    }

    func setLang(_ lang: Lang) {
        settings.lang = lang
        settings.save()
    }

    /// Back to the empty screen.
    func reset() {
        stop()
        draft = ""
        state = AskState()
    }

    /// Shows what is saved for a question, without asking any teacher.
    func open(_ slug: String) {
        stop()
        state = AskState(busy: true)
        run {
            var next = AskState()
            do {
                if let saved = try await Api.saved(slug) { next = .saved(slug, saved, off: self.settings.off) ?? next }
            } catch {
                next.note = Self.note(error)
            }
            if Task.isCancelled { return }
            if next.asked { self.draft = next.question }
            self.state = next
        }
    }

    /// Runs a request, and asks iOS for time to finish it when the app is left (about half a minute).
    private func run(_ work: @escaping @MainActor () async -> Void) {
        let time = BackgroundTime()
        tasks.append(Task {
            await work()
            time.end()
        })
    }

    private func stop() {
        tasks.forEach { $0.cancel() }
        tasks = []
    }

    private static func note(_ error: any Error) -> Note {
        guard let refusal = error as? AskError else { return .wrong }
        if refusal.status == 429 { return .tooMany }
        return refusal.message.isEmpty ? .wrong : .text(refusal.message)
    }
}

/// The time iOS gives an app that was left. It has to be handed back, also when it runs out.
@MainActor
private final class BackgroundTime {
    private var id = UIBackgroundTaskIdentifier.invalid

    init() { id = UIApplication.shared.beginBackgroundTask { [weak self] in self?.end() } }

    func end() {
        UIApplication.shared.endBackgroundTask(id)
        id = .invalid
    }
}
