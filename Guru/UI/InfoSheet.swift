import SwiftUI

/// The privacy policy and the disclaimer: the title bar stays, the text scrolls.
struct InfoSheet: View {
    let title: String
    let sections: [Section]
    let close: String
    @Environment(\.palette) private var palette
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(verbatim: title).font(.headline).accessibilityAddTraits(.isHeader)
                Spacer()
                IconButton(icon: "x", label: close) { dismiss() }
            }
            .padding(EdgeInsets(top: 8, leading: 20, bottom: 6, trailing: 8))
            Divider()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ForEach(sections, id: \.heading) { section in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(verbatim: section.heading).font(.subheadline.weight(.semibold)).accessibilityAddTraits(.isHeader)
                            ForEach(section.paragraphs, id: \.self) { Text(verbatim: $0).font(.subheadline).lineSpacing(3).foregroundStyle(palette.muted) }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
            }
        }
        .foregroundStyle(palette.text)
        .presentationBackground(palette.surface)
        .presentationDragIndicator(.visible)
    }
}
