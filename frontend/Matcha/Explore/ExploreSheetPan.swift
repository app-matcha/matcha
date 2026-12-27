//
//  ExploreSheetPan.swift
//  Matcha
//

import SwiftUI
import UIKit

/// An up or down drag of Explore's sheet.
///
/// NOTE: a system pan recognizer, because it takes over the touch the way a scroll view does, so a card the drag began
/// on lets go. A `DragGesture` runs alongside the card's button: the card opens when the finger lifts, and disabling it
/// meanwhile leaves it greyed out.
struct ExploreSheetPan: UIGestureRecognizerRepresentable {
    /// Whether a drag from this height on screen moves the sheet.
    let canBegin: (CGFloat) -> Bool
    /// Called with how far down the finger has moved.
    let onChange: (Double) -> Void
    /// Called when the finger lifts or the system cancels the drag, with where the finger would have come to rest.
    let onEnd: (Double) -> Void

    /// How long, in seconds, a flick carries on at the speed the finger left with.
    private let coast = 0.2

    func makeCoordinator(converter _: CoordinateSpaceConverter) -> Coordinator {
        Coordinator(canBegin: canBegin)
    }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let recognizer = UIPanGestureRecognizer()
        recognizer.maximumNumberOfTouches = 1
        recognizer.delegate = context.coordinator
        return recognizer
    }

    func updateUIGestureRecognizer(_: UIPanGestureRecognizer, context: Context) {
        context.coordinator.canBegin = canBegin
    }

    func handleUIGestureRecognizerAction(_ recognizer: UIPanGestureRecognizer, context _: Context) {
        // Measured on screen; in the sheet's own space a drag moves the very thing it's measured against.
        let translation = recognizer.translation(in: nil).y
        switch recognizer.state {
        case .began, .changed: onChange(translation)
        case .ended: onEnd(translation + recognizer.velocity(in: nil).y * coast)
        case .cancelled: onEnd(translation)
        default: break
        }
    }

    @MainActor
    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var canBegin: (CGFloat) -> Bool

        init(canBegin: @escaping (CGFloat) -> Bool) {
            self.canBegin = canBegin
        }

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            guard let pan = gestureRecognizer as? UIPanGestureRecognizer else { return false }
            let translation = pan.translation(in: nil)
            // A sideways drag scrolls the shelf under the finger.
            guard abs(translation.y) > abs(translation.x) else { return false }
            return canBegin(pan.location(in: nil).y - translation.y)
        }

        /// Makes the button under the finger, the handle included, wait until this turns out not to be a drag.
        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldBeRequiredToFailBy _: UIGestureRecognizer
        ) -> Bool {
            canBegin(gestureRecognizer.location(in: nil).y)
        }
    }
}
