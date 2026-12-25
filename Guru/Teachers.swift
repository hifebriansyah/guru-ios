enum Lang: String, CaseIterable, Sendable { case id, en }

/// The teachers, in the order the answers are shown: by popularity in Indonesia. The same list as ../guru-web/app/lib/teachers.ts.
enum Teacher: String, CaseIterable, Sendable {
    case islam, protestant, catholic, hinduism, buddhism, confucianism, abism

    /// The site's name for the teacher.
    var id: String { rawValue }

    /// Smaller religions and teachings start switched off.
    var onAtFirst: Bool { [.islam, .protestant, .catholic].contains(self) }

    var order: Int { Self.allCases.firstIndex(of: self)! }

    func title(_ lang: Lang) -> String {
        let en, id: String
        switch self {
        case .islam: (en, id) = ("Sheikh", "Ustadz")
        case .protestant: (en, id) = ("Pastor", "Pendeta")
        case .catholic: (en, id) = ("Father", "Romo")
        case .hinduism: (en, id) = ("Acharya", "Acarya")
        case .buddhism: (en, id) = ("Bhante", "Bhante")
        case .confucianism: (en, id) = ("Laoshi", "Laoshi")
        case .abism: (en, id) = ("Abi", "Abi")
        }
        return lang == .id ? id : en
    }

    func tradition(_ lang: Lang) -> String {
        let en, id: String
        switch self {
        case .islam: (en, id) = ("Islam", "Islam")
        case .protestant: (en, id) = ("Protestant", "Protestan")
        case .catholic: (en, id) = ("Catholic", "Katolik")
        case .hinduism: (en, id) = ("Hinduism", "Hindu")
        case .buddhism: (en, id) = ("Buddhism", "Buddha")
        case .confucianism: (en, id) = ("Confucianism", "Khonghucu")
        case .abism: (en, id) = ("Abism", "Abimisme")
        }
        return lang == .id ? id : en
    }
}
