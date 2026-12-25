import SwiftUI

/// The palette of the site (../guru-web/app/styles/app.css).
struct Palette: Sendable {
    let page: Color
    let blobs: [Color]
    let surface: Color
    let line: Color
    let text: Color
    let muted: Color
    let link: Color
    let error: Color
    let logoText: Color
    /// one colour per card, in the order of the cards
    let rings: [Color]
    let button = Color(hex: 0x2194B8)

    static let light = Palette(
        page: Color(hex: 0xEEF6FB),
        blobs: [Color(hex: 0xAAD9E9, 0.9), Color(hex: 0x77C4CF, 0.55), Color(hex: 0x3871A8, 0.28)],
        surface: .white,
        line: Color(hex: 0x1B2556, 0.1),
        text: Color(hex: 0x1B2556),
        muted: Color(hex: 0x3871A8),
        link: Color(hex: 0x233E86),
        error: Color(hex: 0xB3261E),
        logoText: Color(hex: 0x404040),
        rings: [0x1B2556, 0x233E86, 0x3871A8, 0x2194B8, 0x77C4CF, 0xAAD9E9, 0xF2B84B].map { Color(hex: $0) }
    )

    static let dark = Palette(
        page: Color(hex: 0x0A1B22),
        blobs: [Color(hex: 0x2194B8, 0.3), Color(hex: 0x77C4CF, 0.16), Color(hex: 0x3871A8, 0.24)],
        surface: Color(hex: 0x12303A),
        line: Color(hex: 0xAAD9E9, 0.12),
        text: Color(hex: 0xE8F4F6),
        muted: Color(hex: 0x8FC9D6),
        link: Color(hex: 0x8FD3E0),
        error: Color(hex: 0xF2A097),
        logoText: Color(hex: 0xE8F4F6),
        rings: [0xAAD9E9, 0x77C4CF, 0x5AA6D6, 0x2194B8, 0x8FB4E8, 0x4FB3A9, 0xF2B84B].map { Color(hex: $0) }
    )
}

extension Color {
    init(hex: UInt32, _ opacity: Double = 1) {
        self.init(.sRGB, red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255, opacity: opacity)
    }
}

private struct PaletteKey: EnvironmentKey {
    static let defaultValue = Palette.dark
}

extension EnvironmentValues {
    var palette: Palette {
        get { self[PaletteKey.self] }
        set { self[PaletteKey.self] = newValue }
    }
}

extension Animation {
    static let glide = Animation.timingCurve(0.2, 0.8, 0.2, 1, duration: 0.5)
}

/// The page colour with three soft blobs that stay put while the page scrolls.
struct PageBackground: View {
    @Environment(\.palette) private var palette

    var body: some View {
        GeometryReader { area in
            let far = max(area.size.width, area.size.height)
            ZStack {
                palette.page
                blob(0, UnitPoint(x: 0.1, y: 0.05), far * 0.28)
                blob(1, UnitPoint(x: 0.95, y: 0.3), far * 0.245)
                blob(2, UnitPoint(x: 0.3, y: 1), far * 0.315)
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private func blob(_ index: Int, _ center: UnitPoint, _ radius: CGFloat) -> some View {
        RadialGradient(colors: [palette.blobs[index], palette.blobs[index].opacity(0)], center: center, startRadius: 0, endRadius: radius)
    }
}

/// A Lucide icon (tools/make_icons.py) in a round button of at least 44 points.
struct IconButton: View {
    let icon: String
    let label: String
    var tint: Color?
    var background = Color.clear
    let action: () -> Void
    @Environment(\.palette) private var palette
    @Environment(\.isEnabled) private var enabled

    var body: some View {
        Button(action: action) {
            Icon(icon).foregroundStyle(tint ?? palette.muted).frame(width: 44, height: 44).background(background, in: .circle).contentShape(.circle)
        }
        .buttonStyle(.plain)
        .opacity(enabled ? 1 : 0.4)
        .accessibilityLabel(label)
    }
}

struct Icon: View {
    let name: String
    let size: CGFloat

    init(_ name: String, size: CGFloat = 20) {
        self.name = name
        self.size = size
    }

    var body: some View {
        Image(name).resizable().frame(width: size, height: size).accessibilityHidden(true)
    }
}
