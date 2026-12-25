import SwiftUI

struct DialerView: View {
    @ObservedObject var model: PhoneModel
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack(alignment: .bottom) {
            content

            PhoneTabBar()
                .frame(height: DialerMetrics.tabBarHeight)
                .padding(.horizontal, DialerMetrics.tabBarHorizontalMargin)
                .padding(.bottom, DialerMetrics.tabBarBottomMargin)
                .ignoresSafeArea(.container, edges: .bottom)
        }
        .background(PhoneTheme.background.ignoresSafeArea())
        .animation(
            reduceMotion ? nil : .easeInOut(duration: 0.16),
            value: model.input.isEmpty
        )
    }

    private var content: some View {
        let keypadHeight = DialerMetrics.keypadHeight(
            keyDiameter: DialerMetrics.keyDiameterMaximum
        )

        return VStack(spacing: 0) {
            Color.clear
                .frame(height: DialerMetrics.referenceTopGap)

            DialKeypad(
                onTap: handleKey,
                onLongPressZero: handleLongPressZero
            )
            .frame(height: keypadHeight)
            .frame(maxWidth: .infinity)

            Color.clear.frame(height: DialerMetrics.keypadToCallGap)

            CallControls(
                canDelete: model.canDelete,
                canCall: model.canCall,
                onCall: handleCall,
                onDelete: handleDelete,
                onDeleteLongPress: handleClear
            )

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .overlay(alignment: .top) {
            DialerHeader(text: model.inputText)
        }
    }

    private func handleKey(_ key: DialKey) {
        PhoneFeedback.keyTap()
        KeyTonePlayer.shared.play(key)
        model.append(key.rawValue)
    }

    private func handleLongPressZero() {
        PhoneFeedback.keyLongPress()
        KeyTonePlayer.shared.play(.zero)
        model.appendPlus()
    }

    private func handleDelete() {
        PhoneFeedback.keyTap()
        model.deleteOne()
    }

    private func handleClear() {
        PhoneFeedback.keyLongPress()
        model.clear()
    }

    private func handleCall() {
        guard let url = model.dialURL else { return }
        PhoneFeedback.call()
        openURL(url)
    }
}
