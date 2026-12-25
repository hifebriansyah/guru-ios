import SwiftUI

/// Theme, language, the privacy policy and disclaimer icons, and a switch for every teacher.
struct SettingsMenu: View {
    let model: GuruModel
    let t: Strings
    let onInfo: (Info) -> Void
    @Environment(\.palette) private var palette
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let settings = model.settings
        ScrollView {
            VStack(spacing: 12) {
                HStack(spacing: 8) {
                    Picker(t.theme, selection: Binding { settings.dark } set: { model.setDark($0) }) {
                        Image("sun").accessibilityLabel(t.light).tag(false)
                        Image("moon").accessibilityLabel(t.dark).tag(true)
                    }
                    Picker(t.language, selection: Binding { settings.lang } set: { model.setLang($0) }) {
                        Text(verbatim: "ID").accessibilityLabel("Indonesia").tag(Lang.id)
                        Text(verbatim: "EN").accessibilityLabel("English").tag(Lang.en)
                    }
                    IconButton(icon: "shield", label: t.policyBtn) { onInfo(.policy) }
                    IconButton(icon: "info", label: t.disclaimerBtn) { onInfo(.disclaimer) }
                }
                .pickerStyle(.segmented)
                Divider()
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: typeSize.isAccessibilitySize ? 1 : 2), spacing: 4) {
                    ForEach(Teacher.allCases, id: \.self) { teacher in
                        TeacherSwitch(name: teacher.tradition(settings.lang), on: !settings.off.contains(teacher)) { model.toggle(teacher) }
                    }
                }
                .accessibilityElement(children: .contain)
                .accessibilityLabel(t.teachers)
            }
            .padding(14)
        }
        .scrollBounceBehavior(.basedOnSize)
        .frame(idealWidth: 350, maxWidth: 480)
        .foregroundStyle(palette.text)
        .background(palette.surface, ignoresSafeAreaEdges: .all)
    }
}

/// The switch comes first, then the name; both work it.
private struct TeacherSwitch: View {
    let name: String
    let on: Bool
    let onToggle: () -> Void
    @Environment(\.palette) private var palette

    var body: some View {
        HStack(spacing: 8) {
            Toggle(name, isOn: Binding { on } set: { _ in onToggle() }).labelsHidden().tint(palette.button)
            Text(verbatim: name).font(.subheadline).lineLimit(1).minimumScaleFactor(0.8).frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(.rect).onTapGesture(perform: onToggle).accessibilityHidden(true)
        }
        .frame(minHeight: 44)
    }
}
