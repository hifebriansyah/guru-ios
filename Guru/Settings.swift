import Foundation

/// The user's choices. Dark unless they chose light; Indonesian when the phone is.
struct Settings: Equatable {
    var dark = true
    var lang = Lang.en
    var off: Set<Teacher> = []

    var on: [Teacher] { Teacher.allCases.filter { !off.contains($0) } }

    static func load(from store: UserDefaults = .standard, language: String? = Locale.preferredLanguages.first) -> Settings {
        let known = Set(store.stringArray(forKey: "known") ?? [])
        let off = Set(store.stringArray(forKey: "off") ?? [])
        return Settings(
            dark: store.object(forKey: "dark") as? Bool ?? true,
            lang: store.string(forKey: "lang").flatMap(Lang.init) ?? (language?.hasPrefix("id") == true ? .id : .en),
            // a teacher added by an update, which this phone has not seen yet, starts as Teachers.swift says
            off: Set(Teacher.allCases.filter { known.contains($0.id) ? off.contains($0.id) : !$0.onAtFirst })
        )
    }

    func save(to store: UserDefaults = .standard) {
        store.set(dark, forKey: "dark")
        store.set(lang.rawValue, forKey: "lang")
        store.set(off.map(\.id), forKey: "off")
        store.set(Teacher.allCases.map(\.id), forKey: "known")
    }
}
