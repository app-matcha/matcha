//
//  BadgeRipple.swift
//  Matcha
//

import SwiftUI

/// A ring that spreads out from the coin and fades, each time `trigger` changes.
struct BadgeRipple: View {
    let color: Color
    let scale: Double
    let trigger: Int

    var body: some View {
        Circle()
            .stroke(color, lineWidth: 3)
            .frame(width: 250, height: 250)
            .keyframeAnimator(initialValue: Pose(), trigger: trigger) { view, pose in
                view.scaleEffect(pose.scale).opacity(pose.opacity)
            } keyframes: { _ in
                KeyframeTrack(\.scale) {
                    MoveKeyframe(1)
                    CubicKeyframe(scale, duration: 0.65)
                }
                KeyframeTrack(\.opacity) {
                    MoveKeyframe(0.9)
                    CubicKeyframe(0, duration: 0.65)
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private struct Pose {
        var scale = 1.0
        var opacity = 0.0
    }
}
