import SwiftUI

struct BarcodeView: View {
    let value: String

    var body: some View {
        GeometryReader { proxy in
            let encoding = Code128.encode(value)
            let total = max(encoding?.totalModules ?? 1, 1)
            let module = max(1, floor(proxy.size.width / CGFloat(total)))
            let contentWidth = CGFloat(total) * module
            let originX = floor((proxy.size.width - contentWidth) / 2)
            let quiet = encoding?.quietZoneModules ?? 0

            Canvas { context, size in
                context.fill(
                    Path(CGRect(origin: .zero, size: size)),
                    with: .color(.white)
                )
                guard let encoding else { return }

                let barHeight: CGFloat = 44
                let barTop = (size.height - barHeight) / 2
                var moduleIndex = 0
                for isBar in encoding.modules {
                    if isBar {
                        let rect = CGRect(
                            x: originX + CGFloat(quiet + moduleIndex) * module,
                            y: barTop,
                            width: module,
                            height: barHeight
                        )
                        context.fill(Path(rect), with: .color(.black))
                    }
                    moduleIndex += 1
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("IMEI \(value) 条码")
    }
}
