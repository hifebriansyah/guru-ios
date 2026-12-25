# Guru for iOS

Ask Gurus Their Perspectives: the native iPhone and iPad app of [guru.situs.id](https://guru.situs.id) (project `../guru-web`; the Android app is
`../guru-android`). One question, one answer from each teacher, shown as soon as it is ready. Swift and SwiftUI, no WebView; iOS 17 and later.

## What it does

- The same screen as the site: the logo and the question box in the middle, which glide to the top when the first question is asked.
- Settings in the box: light or dark, Indonesian or English, a switch for each teacher, the privacy policy and the disclaimer. The choices
  are saved on the phone. A teacher switched on while a question is shown is asked right away.
- Citations (Quran, Bible, Catechism, Gita, suttas, Analects, Kitab) are links to the text.
- Share sends the question's address on the site (`https://guru.situs.id/<slug>`). Addresses of the site open in the browser, not in the app: universal links need a paid Apple Developer account and an `apple-app-site-association`
  file on the site.

It talks to the same Worker as the site (`guru-worker.situs.id`, code in `../guru-web/worker/guru.js`). The Worker only answers its own site, so the
app sends the site's address as `Origin`. No key or secret is in the app.

## Build

Needs Xcode 16 or later with an iOS simulator runtime. Open `Guru.xcodeproj` and press Run, or:

```bash
xcodebuild -project Guru.xcodeproj -scheme Guru -destination 'platform=iOS Simulator,name=iPhone 16' test
```

For a real iPhone, choose your team in Xcode under Signing & Capabilities. No other packages are needed. The folders are synchronized:
a new file in them is part of the app without a change to the project file.

## Files

| File | What it is |
|---|---|
| `Guru/Api.swift` | The Worker: `POST /ask` (a stream, one line per teacher) and `GET /answer/<slug>` |
| `Guru/AskState.swift` | What is on the screen, as pure functions |
| `Guru/GuruModel.swift` | Runs the requests and keeps the state |
| `Guru/Cite.swift` | An answer's text to paragraphs, bold, italics and links; same rules as `../guru-web/app/lib/cite.ts` |
| `Guru/Teachers.swift`, `Strings.swift`, `Settings.swift` | The teachers, the wording in both languages, the saved choices |
| `Guru/UI/` | The SwiftUI screens; colours in `Theme.swift` |
| `tools/make_icons.py` | Writes `Assets.xcassets`: the icons ([Lucide](https://lucide.dev), ISC License), the logo and the app icon (needs Pillow) |

A new teacher, a changed text or a new kind of citation on the site has to be copied here by hand.
