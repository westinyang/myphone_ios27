import SwiftUI
import UIKit

/// Catches an upward swipe at window level so a gesture that begins on the
/// home-indicator strip can still dismiss the presented card. The sheet's own
/// pan recognizer and the Home gesture both sit above the SwiftUI content in
/// that strip, so a content-only DragGesture never sees the touch.
struct WindowUpwardSwipeDismiss: UIViewRepresentable {
    let onSwipe: @MainActor () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onSwipe: onSwipe)
    }

    func makeUIView(context: Context) -> WindowSwipeView {
        let view = WindowSwipeView()
        view.isUserInteractionEnabled = false
        view.coordinator = context.coordinator
        return view
    }

    func updateUIView(_ view: WindowSwipeView, context: Context) {
        context.coordinator.onSwipe = onSwipe
        view.coordinator = context.coordinator
        view.attachIfPossible()
    }

    static func dismantleUIView(_ view: WindowSwipeView, coordinator: Coordinator) {
        view.detach()
    }

    @MainActor
    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var onSwipe: @MainActor () -> Void

        init(onSwipe: @escaping @MainActor () -> Void) {
            self.onSwipe = onSwipe
        }

        @objc func handlePan(_ gesture: UIPanGestureRecognizer) {
            guard gesture.state == .ended, let view = gesture.view else { return }
            let translation = gesture.translation(in: view)
            guard translation.y <= -60, abs(translation.y) > abs(translation.x) else { return }
            onSwipe()
        }

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            guard let pan = gestureRecognizer as? UIPanGestureRecognizer,
                  let view = pan.view
            else {
                return false
            }
            let velocity = pan.velocity(in: view)
            return velocity.y < -50 && abs(velocity.y) > abs(velocity.x)
        }

        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
        ) -> Bool {
            true
        }
    }
}

@MainActor
final class WindowSwipeView: UIView {
    var coordinator: WindowUpwardSwipeDismiss.Coordinator?
    private weak var recognizerWindow: UIWindow?
    private var recognizer: UIPanGestureRecognizer?

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if let window {
            attach(to: window)
        } else {
            detach()
        }
    }

    override func willMove(toWindow newWindow: UIWindow?) {
        if newWindow == nil {
            detach()
        }
        super.willMove(toWindow: newWindow)
    }

    private func attach(to window: UIWindow) {
        guard recognizerWindow !== window, let coordinator else { return }
        detach()
        let pan = UIPanGestureRecognizer(
            target: coordinator,
            action: #selector(WindowUpwardSwipeDismiss.Coordinator.handlePan(_:))
        )
        pan.cancelsTouchesInView = false
        pan.delegate = coordinator
        window.addGestureRecognizer(pan)
        recognizer = pan
        recognizerWindow = window
    }

    func attachIfPossible() {
        guard let window else { return }
        attach(to: window)
    }

    func detach() {
        if let recognizer {
            recognizer.view?.removeGestureRecognizer(recognizer)
        }
        recognizer = nil
        recognizerWindow = nil
    }
}
