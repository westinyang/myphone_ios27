import SwiftUI

/// The reference keypad does not use the text `#`, nor the much larger and
/// more slanted SF Symbols `number` glyph. Its number sign is drawn as four
/// flat-ended bars with only a slight lean. These proportions were measured
/// from the 1320×2868 reference: a 21.33×23.67 pt ink box at the 40 pt size.
struct NumberSignGlyph: View {
    enum Variant {
        case key
        case title

        var inkWidthRatio: CGFloat {
            switch self {
            case .key: 21.33 / 40.0
            case .title: 19.33 / 36.0
            }
        }

        var inkHeightRatio: CGFloat {
            switch self {
            case .key: 23.67 / 40.0
            case .title: 20.67 / 36.0
            }
        }
    }

    let fontSize: CGFloat
    let variant: Variant

    /// The advance in the title's glyph run (21.19 pt at 36 pt). The ink is
    /// centered inside it, leaving the measured side bearing on both sides.
    private var advance: CGFloat { fontSize * (21.19 / 36.0) }
    private var inkWidth: CGFloat { fontSize * variant.inkWidthRatio }
    private var inkHeight: CGFloat { fontSize * variant.inkHeightRatio }

    var body: some View {
        Canvas { context, size in
            let xOffset = (size.width - inkWidth) / 2
            let width = inkWidth
            let height = inkHeight

            var path = Path()
            // Two horizontal bars, both spanning the full ink width.
            path.addRect(
                CGRect(x: xOffset, y: height * 0.25000, width: width, height: height * 0.11268)
            )
            path.addRect(
                CGRect(x: xOffset, y: height * 0.61620, width: width, height: height * 0.11972)
            )

            // Two nearly upright, slightly left-leaning vertical bars.
            addBar(
                to: &path,
                topCenter: 0.29492,
                bottomCenter: 0.24805,
                halfWidth: 0.06445,
                xOffset: xOffset,
                width: width,
                height: height
            )
            addBar(
                to: &path,
                topCenter: 0.72656,
                bottomCenter: 0.67773,
                halfWidth: 0.06445,
                xOffset: xOffset,
                width: width,
                height: height
            )
            context.fill(path, with: .color(Color.primary))
        }
        .frame(width: advance, height: inkHeight)
        .accessibilityHidden(true)
    }

    private func addBar(
        to path: inout Path,
        topCenter: CGFloat,
        bottomCenter: CGFloat,
        halfWidth: CGFloat,
        xOffset: CGFloat,
        width: CGFloat,
        height: CGFloat
    ) {
        let topLeft = xOffset + (topCenter - halfWidth) * width
        let topRight = xOffset + (topCenter + halfWidth) * width
        let bottomLeft = xOffset + (bottomCenter - halfWidth) * width
        let bottomRight = xOffset + (bottomCenter + halfWidth) * width
        path.move(to: CGPoint(x: topLeft, y: 0))
        path.addLine(to: CGPoint(x: topRight, y: 0))
        path.addLine(to: CGPoint(x: bottomRight, y: height))
        path.addLine(to: CGPoint(x: bottomLeft, y: height))
        path.closeSubpath()
    }
}
