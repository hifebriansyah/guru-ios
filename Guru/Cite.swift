import Foundation

// The teachers never write addresses: they write citation tags like [[quran 2:286]] and this builds the link, only when the tag has
// exactly the expected shape. Anything else stays plain text, so a made-up reference can never become a made-up link.
// The same rules as ../guru-web/app/lib/cite.ts.

private let surahs = """
    al-fatihah al-baqarah ali-imran an-nisa al-maidah al-anam al-araf al-anfal at-taubah yunus hud yusuf ar-rad ibrahim al-hijr an-nahl \
    al-isra al-kahf maryam thaha al-anbiya al-hajj al-muminun an-nur al-furqan asy-syuara an-naml al-qashash al-ankabut ar-rum luqman as-sajdah al-ahzab \
    saba fathir yasin ash-shaffat shad az-zumar ghafir fushshilat asy-syura az-zukhruf ad-dukhan al-jatsiyah al-ahqaf muhammad al-fath al-hujurat qaf \
    adz-dzariyat at-thur an-najm al-qamar ar-rahman al-waqiah al-hadid al-mujadilah al-hasyr al-mumtahanah ash-shaff al-jumuah al-munafiqun at-taghabun \
    at-thalaq at-tahrim al-mulk al-qalam al-haqqah al-maarij nuh al-jinn al-muzzammil al-muddatstsir al-qiyamah al-insan al-mursalat an-naba an-naziat \
    abasa at-takwir al-infithar al-muthaffifin al-insyiqaq al-buruj at-thariq al-ala al-ghasyiyah al-fajr al-balad asy-syams al-lail adh-dhuha al-insyirah \
    at-tin al-alaq al-qadr al-bayyinah az-zalzalah al-adiyat al-qariah at-takatsur al-ashr al-humazah al-fil quraisy al-maun al-kautsar al-kafirun an-nashr \
    al-lahab al-ikhlash al-falaq an-nas
    """.split(separator: " ").map(String.init)
private let analects = """
    xue-er wei-zheng ba-yi li-ren gong-ye-chang yong-ye shu-er tai-bo zi-han xiang-dang xian-jin yan-yuan zi-lu xian-wen wei-ling-gong \
    ji-shi yang-huo wei-zi zi-zhang yao-yue
    """.split(separator: " ").map(String.init)

struct Citation: Equatable {
    let url: String
    let label: String
}

func citation(_ tag: String, _ arg: String, _ lang: Lang) -> Citation? {
    func named(_ number: Substring, in names: [String]) -> String? {
        Int(number).flatMap { names.indices.contains($0 - 1) ? names[$0 - 1] : nil }
    }
    switch tag.lowercased() {
    case "quran":
        guard let m = arg.wholeMatch(of: /([0-9]{1,3}):([0-9]{1,3})(?:[-–][0-9]{1,3})?/), let surah = named(m.1, in: surahs) else { return nil }
        return Citation(url: "https://quran.situs.id/\(lang.rawValue)/\(surah)#ayat-\(m.2)", label: "Quran \(arg)")
    case "bible":
        guard arg.wholeMatch(of: /[1-3]? ?[A-Za-z][A-Za-z ]{1,24} [0-9]{1,3}(?::[0-9]{1,3}(?:[-–][0-9]{1,3})?)?/) != nil else { return nil }
        return Citation(url: "https://www.biblegateway.com/passage/?search=\(encoded(arg))", label: arg)
    case "ccc":
        guard arg.wholeMatch(of: /[0-9]{1,4}/) != nil else { return nil }
        return Citation(url: "https://www.scborromeo.org/ccc/para/\(arg).htm", label: "CCC \(arg)")
    case "gita":
        guard let m = arg.wholeMatch(of: /([0-9]{1,2})\.([0-9]{1,3})(?:[-–][0-9]{1,3})?/) else { return nil }
        return Citation(url: "https://www.holy-bhagavad-gita.org/chapter/\(m.1)/verse/\(m.2)", label: "Bhagavad Gita \(arg)")
    case "sutta":
        guard let m = arg.lowercased().wholeMatch(of: /(dn|mn|sn|an|snp|ud|iti)([0-9]{1,3}(?:\.[0-9]{1,3})?)/) else { return nil }
        return Citation(url: "https://suttacentral.net/\(m.0)", label: "\(m.1.uppercased()) \(m.2)")
    case "abism":
        guard let m = arg.wholeMatch(of: /([0-9]{1,2}):([0-9]{1,2}):([0-9]{1,2})/) else { return nil }
        return Citation(url: "https://abimisme.situs.id/kitab/\(m.1)/\(m.2)/\(m.3)", label: "Kitab \(arg)")
    case "analects":
        guard let m = arg.wholeMatch(of: /([0-9]{1,2})\.[0-9]{1,2}/), let chapter = named(m.1, in: analects) else { return nil }
        return Citation(url: "https://ctext.org/analects/\(chapter)/ens", label: "Analects \(arg)")
    default:
        return nil
    }
}

/// For a piece of an address: everything but the plainest characters is escaped.
func encoded(_ text: String) -> String {
    let plain = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~")
    return text.addingPercentEncoding(withAllowedCharacters: plain) ?? ""
}

/// A piece of an answer with one look.
struct Span: Equatable {
    var text: String
    var bold = false
    var italic = false
    var url: String?
}

/// The model's text -> paragraphs of spans: **bold**, *italics* and citation links; everything else is plain text.
func parseAnswer(_ text: String, _ lang: Lang) -> [[Span]] {
    text.trimmingCharacters(in: .whitespacesAndNewlines).split(separator: /\n{2,}/).map { spans(String($0), Span(text: ""), lang) }
}

private func spans(_ text: String, _ look: Span, _ lang: Lang) -> [Span] {
    var out: [Span] = []
    func add(_ text: Substring, url: String? = nil) {
        var span = look
        span.text = String(text)
        span.url = url
        out.append(span)
    }
    var at = text.startIndex
    for m in text.matches(of: /\[\[([A-Za-z0-9_]+)\s+([^\]]{1,40})\]\]|\*\*\*(.+?)\*\*\*|\*\*(.+?)\*\*(?!\*)|\*(.+?)\*/) {
        if m.range.lowerBound > at { add(text[at..<m.range.lowerBound]) }
        at = m.range.upperBound
        var inner = look
        if let tag = m.1, let arg = m.2.map({ $0.trimmingCharacters(in: .whitespaces) }) {
            let cite = citation(String(tag), arg, lang)
            add(Substring(cite?.label ?? arg), url: cite?.url)
        } else if let both = m.3 {
            inner.bold = true
            inner.italic = true
            out += spans(String(both), inner, lang)
        } else if let bold = m.4 {
            inner.bold = true
            out += spans(String(bold), inner, lang)
        } else if let italic = m.5 {
            inner.italic = true
            out += spans(String(italic), inner, lang)
        }
    }
    if at < text.endIndex { add(text[at...]) }
    return out
}
