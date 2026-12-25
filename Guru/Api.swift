import Foundation

/// One line of a streamed answer (POST /ask of ../guru-web/worker/guru.js).
enum Line: Equatable, Sendable {
    /// The first line: which teachers will answer (the others say `decline`), or `outOfScope` with a `message` when none can.
    struct Screener: Equatable, Sendable {
        var slug: String?
        var outOfScope = false
        var message = ""
        var religions: [String]?
        var decline = ""
    }

    case screener(Screener)
    /// A teacher's answer; nil when that teacher failed.
    case answer(id: String, text: String?)

    init(json: Data) throws {
        struct Raw: Decodable {
            let id: String
            let answer, slug, message, decline: String?
            let outOfScope: Bool?
            let religions: [String]?
        }
        let raw = try JSONDecoder().decode(Raw.self, from: json)
        self = raw.id == "screener"
            ? .screener(Screener(slug: raw.slug.full, outOfScope: raw.outOfScope ?? false, message: raw.message ?? "", religions: raw.religions, decline: raw.decline ?? ""))
            : .answer(id: raw.id, text: raw.answer.full)
    }
}

private extension String? {
    /// An empty text is as good as none.
    var full: String? { self == "" ? nil : self }
}

/// What is saved for an address (GET /answer/<slug>).
struct Saved: Equatable, Sendable {
    var question: String
    var answers: [String: String]
    var outOfScope = false
    var message = ""

    init(question: String, answers: [String: String], outOfScope: Bool = false, message: String = "") {
        (self.question, self.answers, self.outOfScope, self.message) = (question, answers, outOfScope, message)
    }

    init(json: Data) throws {
        struct Raw: Decodable {
            let question: String
            let answers: [String: String]?
            let outOfScope: Bool?
            let message: String?
        }
        let raw = try JSONDecoder().decode(Raw.self, from: json)
        self.init(question: raw.question, answers: raw.answers ?? [:], outOfScope: raw.outOfScope ?? false, message: raw.message ?? "")
    }
}

/// The Worker refused; `message` is its reason.
struct AskError: Error {
    let status: Int
    let message: String
}

enum Api {
    static let site = "https://guru.situs.id"
    private static let worker = "https://guru-worker.situs.id"

    static func shareURL(_ slug: String) -> URL { URL(string: "\(site)/\(encoded(slug))")! }

    /// Asks the teachers and hands over every line as soon as it arrives.
    static func ask(_ question: String, _ teachers: [Teacher], onLine: @MainActor (Line) -> Void) async throws {
        struct Body: Encodable { let question: String, teachers: [String] }
        var request = request("/ask")
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(Body(question: question, teachers: teachers.map(\.id)))

        let (bytes, response) = try await URLSession.shared.bytes(for: request)
        // not bytes.lines: that also splits at characters which may stand inside an answer (U+2028)
        var line = Data()
        for try await byte in bytes {
            if byte != UInt8(ascii: "\n") {
                line.append(byte)
            } else if !line.isEmpty, status(response) == 200 {
                await onLine(try Line(json: line))
                line.removeAll()
            }
        }
        if status(response) != 200 { throw refusal(response, line) }
        if !line.isEmpty { await onLine(try Line(json: line)) }
    }

    /// What is saved for an address, or nil when nothing is. Asks no teacher.
    static func saved(_ slug: String) async throws -> Saved? {
        let (data, response) = try await URLSession.shared.data(for: request("/answer/\(encoded(slug))"))
        switch status(response) {
        case 200: return try Saved(json: data)
        case 404: return nil
        default: throw refusal(response, data)
        }
    }

    private static func request(_ path: String) -> URLRequest {
        var request = URLRequest(url: URL(string: worker + path)!, cachePolicy: .reloadIgnoringLocalCacheData)
        request.timeoutInterval = 100 // without any data; the Worker tries a teacher up to three times, 25 seconds each
        request.setValue(site, forHTTPHeaderField: "Origin") // the Worker only answers its own site (ALLOWED_ORIGINS)
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0"
        request.setValue("GuruiOS/\(version)", forHTTPHeaderField: "User-Agent")
        request.setValue("identity", forHTTPHeaderField: "Accept-Encoding") // compression could hold lines back
        return request
    }

    private static func status(_ response: URLResponse) -> Int { (response as? HTTPURLResponse)?.statusCode ?? 0 }

    private static func refusal(_ response: URLResponse, _ body: Data) -> AskError {
        struct Raw: Decodable { let error: String }
        return AskError(status: status(response), message: (try? JSONDecoder().decode(Raw.self, from: body))?.error ?? "")
    }
}
