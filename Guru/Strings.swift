/// A heading and its paragraphs.
struct Section: Sendable {
    let heading: String
    let paragraphs: [String]

    init(_ heading: String, _ paragraphs: [String]) {
        self.heading = heading
        self.paragraphs = paragraphs
    }
}

/// The wording of the app, in both languages; the same as ../guru-web/app/i18n. The language setting is only for the app: the teachers answer in
/// the language of the question.
struct Strings: Sendable {
    let intro: String
    let label: String
    let placeholder: String
    let ask: String
    let thinking: String
    let failed: String
    let decline: String
    let tooMany: String
    let wrong: String
    let none: String
    let policyBtn: String
    let close: String
    let disclaimerBtn: String
    let theme: String
    let light: String
    let dark: String
    let language: String
    let teachers: String
    let settings: String
    let share: String
    let disclaimer: [Section]
    let policy: [Section]

    static func of(_ lang: Lang) -> Strings { lang == .id ? indonesian : english }

    static let english = Strings(
        intro: "Ask Gurus Their Perspectives",
        label: "Your question",
        placeholder: "Does heaven exist?",
        ask: "Ask",
        thinking: "Thinking…",
        failed: "This teacher could not answer right now.",
        decline: "As {title}, I can't answer that question.",
        tooMany: "Too many questions. Please wait a minute.",
        wrong: "Something went wrong.",
        none: "Switch on at least one teacher in the menu.",
        policyBtn: "Privacy policy",
        close: "Close",
        disclaimerBtn: "Disclaimer",
        theme: "Theme",
        light: "Light",
        dark: "Dark",
        language: "Language",
        teachers: "Teachers",
        settings: "Settings",
        share: "Share",
        disclaimer: [
            Section(
                "Warning",
                [
                    "AI can give wrong answers. Everything here is written by AI, and AI can misquote a text, mix up details, or sound surer than it should.",
                    "Do not use this platform to find a 100% certain truth. Always double-check what the AI tells you against other sources.",
                ]
            ),
            Section(
                "Default Active Gurus",
                [
                    "By default, teachings (the ‑isms) are disabled. This isn't about favouring one group over another; it's simply a practical decision to manage token usage and maintain consistency.",
                    "As the project grows, and we have a larger budget or see greater interest in the teachings (‑isms), we'll certainly reconsider enabling them by default.",
                ]
            ),
            Section(
                "Default Guru Order",
                [
                    "By default, gurus are listed according to their popularity in Indonesia. We may introduce the ability to customise their order in the future.",
                ]
            ),
            Section(
                "Abism",
                [
                    "This teaching is included purely for fun. We understand that it might not be everyone's cup of tea, but we kindly ask you to respect our decision to include it. After all, a little humour never hurts!",
                ]
            ),
        ],
        policy: [
            Section(
                "What we keep",
                [
                    "Every question you ask and every answer you get is saved on our servers (a log and a database), together with your IP address, country and app version.",
                ]
            ),
            Section(
                "Why",
                [
                    "To keep the service working, to find mistakes, and to reuse an answer when someone asks the same question again, so we do not have to ask the AI twice.",
                ]
            ),
            Section(
                "Links",
                [
                    "Each question gets its own page address, made from the words of the question. Anyone who has that address can read the question and its answers.",
                ]
            ),
            Section(
                "The AI",
                [
                    "Your question is sent to Google's Gemini models, which write the answers. Please read Google's own policy for how it handles what it receives.",
                ]
            ),
            Section(
                "Your device",
                [
                    "This app has no accounts and no trackers. Your phone remembers only your choices (theme, language, which teachers are on).",
                ]
            ),
            Section(
                "Please",
                [
                    "Do not put personal details in your question (your name, address, phone number, health or family details). Questions are saved and may be reused.",
                ]
            ),
        ]
    )

    static let indonesian = Strings(
        intro: "Tanya Guru Pendapat Mereka",
        label: "Pertanyaanmu",
        placeholder: "apa surga itu ada?",
        ask: "Tanya",
        thinking: "Sedang berpikir…",
        failed: "Guru ini belum bisa menjawab sekarang.",
        decline: "Sebagai {title}, saya tidak dapat menjawab pertanyaan itu.",
        tooMany: "Terlalu banyak pertanyaan. Tunggu semenit.",
        wrong: "Terjadi kesalahan.",
        none: "Aktifkan setidaknya satu guru di menu.",
        policyBtn: "Kebijakan privasi",
        close: "Tutup",
        disclaimerBtn: "Penafian",
        theme: "Tema",
        light: "Terang",
        dark: "Gelap",
        language: "Bahasa",
        teachers: "Guru",
        settings: "Pengaturan",
        share: "Bagikan",
        disclaimer: [
            Section(
                "Peringatan",
                [
                    "AI bisa salah menjawab. Semua jawaban di sini ditulis oleh AI, dan AI bisa salah mengutip teks, mencampuradukkan detail, atau terdengar lebih yakin daripada seharusnya.",
                    "Jangan gunakan platform ini untuk mencari kebenaran 100%. Selalu periksa ulang informasi dari AI dengan sumber lain.",
                ]
            ),
            Section(
                "Guru Aktif",
                [
                    "Secara default, ajaran (‑isme) dinonaktifkan. Ini bukan soal memihak satu kelompok dibanding yang lain, melainkan keputusan praktis untuk mengatur penggunaan token dan menjaga konsistensi.",
                    "Seiring proyek ini berkembang, dan ketika anggaran kami lebih besar atau minat pada ajaran (‑isme) meningkat, kami pasti akan mempertimbangkan kembali untuk mengaktifkannya secara default.",
                ]
            ),
            Section(
                "Urutan Guru",
                [
                    "Secara default, guru ditampilkan menurut popularitasnya di Indonesia. Kami mungkin menghadirkan kemampuan untuk mengatur urutannya di masa depan.",
                ]
            ),
            Section(
                "Abimisme",
                [
                    "Ajaran ini disertakan murni untuk hiburan. Kami paham ini mungkin bukan selera semua orang, tetapi kami mohon pengertiannya. Semoga, sedikit humor dapat memberikan senyuman!",
                ]
            ),
        ],
        policy: [
            Section(
                "Yang kami simpan",
                [
                    "Setiap pertanyaan dan jawaban disimpan di server kami (log dan basis data), bersama alamat IP, negara, dan versi aplikasi.",
                ]
            ),
            Section(
                "Untuk apa",
                [
                    "Agar layanan tetap berjalan, untuk menemukan kesalahan, dan untuk memakai ulang jawaban bila ada yang menanyakan hal yang sama, sehingga AI tidak perlu ditanya dua kali.",
                ]
            ),
            Section(
                "Tautan",
                [
                    "Setiap pertanyaan punya alamat halaman sendiri yang dibuat dari kata-kata pertanyaannya. Siapa pun yang punya alamat itu bisa membaca pertanyaan dan jawabannya.",
                ]
            ),
            Section(
                "AI",
                [
                    "Pertanyaanmu dikirim ke model Gemini milik Google yang menulis jawabannya. Baca kebijakan Google sendiri untuk tahu bagaimana data itu diperlakukan.",
                ]
            ),
            Section(
                "Perangkatmu",
                [
                    "Aplikasi ini tidak punya akun dan tidak punya pelacak. Ponselmu hanya mengingat pilihanmu (tema, bahasa, guru mana yang aktif).",
                ]
            ),
            Section(
                "Mohon",
                [
                    "Jangan menulis data pribadi dalam pertanyaan (nama, alamat, nomor telepon, data kesehatan atau keluarga). Pertanyaan disimpan dan bisa dipakai ulang.",
                ]
            ),
        ]
    )
}
