// What is on the screen: the question and its cards. Pure functions, so it is easy to test; GuruModel runs them.

enum CardStatus { case waiting, answer, failed, declined }

/// One card. `teacher` is nil for the screener's own card. `text` is the answer, or the words of a teacher who declines ("" = our own wording).
struct Card: Equatable {
    var teacher: Teacher?
    var status: CardStatus
    var text = ""
}

enum Note: Equatable {
    case noTeacher, tooMany, wrong
    case text(String)
}

struct AskState: Equatable {
    var question = ""
    /// false until the first question: the logo and the box are in the middle of the screen
    var asked = false
    var busy = false
    /// no teacher can answer this question: only the screener's card is shown
    var outOfScope = false
    var note: Note?
    var cards: [Card] = []
    /// the address of the question on the site, for sharing
    var slug: String?

    func has(_ teacher: Teacher) -> Bool { cards.contains { $0.teacher == teacher } }
}

extension AskState {
    static func start(_ question: String, _ teachers: [Teacher]) -> AskState {
        teachers.isEmpty
            ? AskState(question: question, asked: true, note: .noTeacher)
            : AskState(question: question, asked: true, busy: true, cards: teachers.map { Card(teacher: $0, status: .waiting) })
    }

    /// A saved question, or nil when there is nothing to show for the teachers that are on.
    static func saved(_ slug: String, _ saved: Saved, off: Set<Teacher>) -> AskState? {
        let screened = saved.outOfScope && !saved.message.isEmpty
        let cards = screened
            ? [Card(status: .answer, text: saved.message)]
            : Teacher.allCases.filter { !off.contains($0) }.compactMap { t in saved.answers[t.id].map { Card(teacher: t, status: .answer, text: $0) } }
        return cards.isEmpty ? nil : AskState(question: saved.question, asked: true, outOfScope: screened, cards: cards, slug: slug)
    }

    /// `added` is the teacher that was switched on while a question was shown: its request says nothing about the other cards.
    mutating func take(_ line: Line, added: Teacher? = nil) {
        switch line {
        case let .answer(id, text):
            for i in cards.indices where cards[i].teacher?.id == id {
                cards[i].status = text == nil ? .failed : .answer
                if let text { cards[i].text = text }
            }
        case let .screener(screener):
            slug = screener.slug ?? slug
            if screener.outOfScope {
                if let added {
                    remove(added)
                } else {
                    outOfScope = true
                    cards = [Card(status: .answer, text: screener.message)]
                }
            } else if let religions = screener.religions {
                for i in cards.indices {
                    guard let teacher = cards[i].teacher, !religions.contains(teacher.id), added == nil || teacher == added else { continue }
                    cards[i].status = .declined
                    cards[i].text = screener.decline
                }
            }
        }
    }

    /// The stream is over: a card that never got a line failed.
    mutating func settle(only teacher: Teacher? = nil) {
        for i in cards.indices where cards[i].status == .waiting && (teacher == nil || cards[i].teacher == teacher) { cards[i].status = .failed }
    }

    /// The request broke. Answers that did arrive stay; with none, only the note is shown.
    mutating func fail(_ note: Note) {
        if cards.contains(where: { $0.status == .answer }) {
            settle()
        } else {
            cards = []
            self.note = note
        }
    }

    /// Switched on while a question is shown: its card goes in its place.
    mutating func add(_ teacher: Teacher) {
        if outOfScope || has(teacher) { return }
        note = nil
        let place = cards.firstIndex { ($0.teacher?.order ?? -1) > teacher.order } ?? cards.endIndex
        cards.insert(Card(teacher: teacher, status: .waiting), at: place)
    }

    mutating func remove(_ teacher: Teacher) { cards.removeAll { $0.teacher == teacher } }
}
