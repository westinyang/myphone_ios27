import SwiftUI

struct DialerView: View {
    @ObservedObject var model: PhoneModel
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
                onPress: handleKeyPress,
                onRelease: handleKeyRelease,
                onLongPressZero: handleLongPressZero
            )
            // A completing secret-code key can present the sheet while the
            // finger is still down. Rebuild the pad for the new presentation
            // state so its touch bookkeeping cannot remain stuck after the
            // covered gesture is cancelled.
            .id(model.activeSheet == nil)
            .frame(height: keypadHeight)
            .frame(maxWidth: .infinity)

            Color.clear.frame(height: DialerMetrics.keypadToCallGap)

            CallControls(
                canDelete: model.canDelete,
                onCall: {},
                onDelete: handleDelete
            )

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .overlay(alignment: .top) {
            DialerHeader(text: model.inputText)
        }
    }

    private func handleKeyPress(_ key: DialKey) {
        PhoneFeedback.keyTap()
        KeyTonePlayer.shared.press(key)
        model.append(key.rawValue)
    }

    private func handleKeyRelease(_ key: DialKey) {
        KeyTonePlayer.shared.release(key)
    }

    private func handleLongPressZero() {
        PhoneFeedback.keyLongPress()
        model.replaceTrailingZeroWithPlus()
    }

    private func handleDelete() {
        model.deleteOne()
    }

}
