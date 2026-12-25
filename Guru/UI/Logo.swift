import SwiftUI

/// The logo and the name; a tap goes back to the empty screen. `small`: at the top of the screen, half as big.
struct Logo: View {
    let small: Bool
    let action: () -> Void
    @Environment(\.palette) private var palette

    var body: some View {
        let scale: CGFloat = small ? 0.5 : 1
        Button(action: action) {
            HStack(spacing: 12) {
                Mark().frame(width: 72, height: 72)
                Text(verbatim: "Guru").font(.system(size: 51, weight: .bold)).kerning(-1.5).foregroundStyle(palette.logoText).fixedSize()
            }
            .shadow(color: Color(hex: 0x808080, 0.5), radius: 1)
            .padding(12)
            .contentShape(.rect)
            .scaleEffect(scale)
            .frame(height: 84 * scale)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Guru")
        .accessibilityAddTraits(.isHeader)
    }
}

/// Three rings, the top right cut out like a G. The same shapes and colours as ../guru-web/app/components/Logo.tsx: change both together.
private struct Mark: View {
    private static let rings: [(radius: CGFloat, width: CGFloat, color: UInt32)] = [(21.24, 5.52, 0x4F8FCB), (16.05, 4.86, 0x77C4CF), (10.1, 7.1, 0xA3D6E7)]

    var body: some View {
        Canvas { canvas, size in
            canvas.scaleBy(x: size.width / 48, y: size.height / 48)
            canvas.drawLayer { layer in
                var cut = Path()
                cut.addLines([CGPoint(x: 24, y: 24), CGPoint(x: 49, y: 7.85), CGPoint(x: 49, y: 24.33), CGPoint(x: 24, y: 24.33)])
                cut.closeSubpath()
                layer.clip(to: cut, options: .inverse)
                for ring in Self.rings {
                    let circle = Path(ellipseIn: CGRect(x: 24 - ring.radius, y: 24 - ring.radius, width: ring.radius * 2, height: ring.radius * 2))
                    layer.stroke(circle, with: .color(Color(hex: ring.color)), lineWidth: ring.width)
                }
            }
            canvas.fill(Path(CGRect(x: 23.1, y: 24.33, width: 8, height: 3.02)), with: .color(Color(hex: Self.rings[2].color)))
        }
    }
}
