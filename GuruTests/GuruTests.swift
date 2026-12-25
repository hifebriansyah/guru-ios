import Foundation
import Testing
@testable import Guru

struct ApiTests {
    private func line(_ json: String) throws -> Line { try Line(json: Data(json.utf8)) }

    @Test func readsTheLinesOfAStream() throws {
        #expect(try line(#"{"id":"screener","slug":"a-b","religions":["islam"],"decline":"As {title}, no."}"#)
            == .screener(.init(slug: "a-b", religions: ["islam"], decline: "As {title}, no.")))
        #expect(try line(#"{"id":"screener","outOfScope":true,"message":"no"}"#) == .screener(.init(outOfScope: true, message: "no")))
        #expect(try line(#"{"id":"islam","title":"Ustadz","tradition":"Islam","answer":"yes"}"#) == .answer(id: "islam", text: "yes"))
        #expect(try line(#"{"id":"islam","error":"Gemini 503"}"#) == .answer(id: "islam", text: nil))
    }

    @Test func readsASavedQuestion() throws {
        let json = #"{"question":"q","answers":{"islam":"yes"},"outOfScope":false,"message":""}"#
        #expect(try Saved(json: Data(json.utf8)) == Saved(question: "q", answers: ["islam": "yes"]))
    }

    @Test func anAddressIsEncoded() { #expect(Api.shareURL("apa itu").absoluteString == "https://guru.situs.id/apa%20itu") }
}

struct AskStateTests {
    private let asked = AskState.start("q", [.islam, .catholic])

    private func after(_ state: AskState, _ change: (inout AskState) -> Void) -> AskState {
        var state = state
        change(&state)
        return state
    }

    @Test func noTeacherSwitchedOnGivesANoteAndNoRequest() {
        let s = AskState.start("q", [])
        #expect(s.note == .noTeacher)
        #expect(!s.busy)
    }

    @Test func teachersThatAreNotPickedDecline() {
        let s = after(asked) { $0.take(.screener(.init(slug: "slug", religions: ["islam"], decline: "As {title}, no."))) }
        #expect(s.cards == [Card(teacher: .islam, status: .waiting), Card(teacher: .catholic, status: .declined, text: "As {title}, no.")])
        #expect(s.slug == "slug")
    }

    @Test func answersAndFailuresFillTheirOwnCard() {
        let s = after(asked) {
            $0.take(.answer(id: "catholic", text: "yes"))
            $0.take(.answer(id: "islam", text: nil))
        }
        #expect(s.cards == [Card(teacher: .islam, status: .failed), Card(teacher: .catholic, status: .answer, text: "yes")])
    }

    @Test func outOfScopeShowsOnlyTheScreener() {
        let s = after(asked) { $0.take(.screener(.init(outOfScope: true, message: "not for us"))) }
        #expect(s.cards == [Card(status: .answer, text: "not for us")])
        #expect(after(s) { $0.add(.abism) } == s)
    }

    @Test func anAddedTeacherGoesInItsPlaceAndLeavesTheOtherCardsAlone() {
        let s = after(asked) { $0.add(.protestant) }
        #expect(s.cards.map(\.teacher) == [.islam, .protestant, .catholic])
        let declined = after(s) { $0.take(.screener(.init(religions: [])), added: .protestant) }
        #expect(declined.cards.map(\.status) == [.waiting, .declined, .waiting])
        #expect(after(s) { $0.take(.screener(.init(outOfScope: true, message: "no")), added: .protestant) }.cards == asked.cards)
    }

    @Test func aBrokenRequestKeepsTheAnswersThatArrived() {
        let empty = after(asked) { $0.fail(.wrong) }
        #expect(empty.note == .wrong)
        #expect(empty.cards.isEmpty)
        let s = after(asked) {
            $0.take(.answer(id: "islam", text: "yes"))
            $0.fail(.wrong)
        }
        #expect(s.note == nil)
        #expect(s.cards.map(\.status) == [.answer, .failed])
    }

    @Test func aSavedQuestionShowsTheTeachersThatAreOn() {
        var saved = Saved(question: "q", answers: ["catholic": "c", "islam": "i", "abism": "a", "unknown": "u"])
        #expect(AskState.saved("s", saved, off: [.abism])?.cards.map(\.teacher) == [.islam, .catholic])
        #expect(AskState.saved("s", saved, off: Set(Teacher.allCases)) == nil)
        (saved.outOfScope, saved.message) = (true, "no")
        #expect(AskState.saved("s", saved, off: [])?.cards == [Card(status: .answer, text: "no")])
    }
}

struct CiteTests {
    private func url(_ tag: String, _ arg: String) -> String? { citation(tag, arg, .id)?.url }

    @Test func everyKindOfReferenceBecomesItsLink() {
        #expect(url("quran", "2:286") == "https://quran.situs.id/id/al-baqarah#ayat-286")
        #expect(url("quran", "114:1-3") == "https://quran.situs.id/id/an-nas#ayat-1")
        #expect(url("bible", "1 Corinthians 2:9") == "https://www.biblegateway.com/passage/?search=1%20Corinthians%202%3A9")
        #expect(url("ccc", "1234") == "https://www.scborromeo.org/ccc/para/1234.htm")
        #expect(url("gita", "2.47") == "https://www.holy-bhagavad-gita.org/chapter/2/verse/47")
        #expect(url("sutta", "AN3.65") == "https://suttacentral.net/an3.65")
        #expect(url("abism", "1:3:5") == "https://abimisme.situs.id/kitab/1/3/5")
        #expect(url("analects", "4.15") == "https://ctext.org/analects/li-ren/ens")
    }

    @Test func aMadeUpReferenceNeverBecomesALink() {
        for (tag, arg) in [("quran", "115:1"), ("quran", "0:1"), ("analects", "21.1"), ("sutta", "dn/../x"), ("web", "example.com")] {
            #expect(url(tag, arg) == nil)
        }
        #expect(parseAnswer("see [[quran 115:1]]", .en) == [[Span(text: "see "), Span(text: "115:1")]])
    }

    @Test func boldItalicsLinksAndParagraphs() {
        #expect(parseAnswer("A **bold *word*** and *soft*.\n\n([[ccc 27]])\nnext <b>", .en) == [
            [Span(text: "A "), Span(text: "bold ", bold: true), Span(text: "word", bold: true, italic: true), Span(text: " and "), Span(text: "soft", italic: true), Span(text: ".")],
            [Span(text: "("), Span(text: "CCC 27", url: "https://www.scborromeo.org/ccc/para/27.htm"), Span(text: ")\nnext <b>")],
        ])
        #expect(parseAnswer("***x***", .en) == [[Span(text: "x", bold: true, italic: true)]])
    }
}

struct QuestionTests {
    @Test func onlyTheReturnKeySends() {
        #expect(isReturn("why?\n", after: "why?"))
        #expect(isReturn("wh\ny?", after: "why?"))
        #expect(isReturn("a\n\nb", after: "a\nb"))
        #expect(!isReturn("why?!", after: "why?"))
        #expect(!isReturn("a\nb", after: ""))
        #expect(!isReturn("why", after: "why?"))
    }
}
