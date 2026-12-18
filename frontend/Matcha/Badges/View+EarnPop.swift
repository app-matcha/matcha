//
//  View+EarnPop.swift
//  Matcha
//

import SwiftUI

private struct CoinPose {
    var scaleX = 1.0
    var scaleY = 1.0
    var rotation = 0.0
}

extension View {
    /// The coin's squash and stretch when the badge unlocks, then the settle back to size.
    func earnPop(trigger: Int) -> some View {
        keyframeAnimator(initialValue: CoinPose(), trigger: trigger) { view, pose in
            view
                .scaleEffect(x: pose.scaleX, y: pose.scaleY)
                .rotationEffect(.degrees(pose.rotation))
        } keyframes: { _ in
            KeyframeTrack(\.scaleX) {
                CubicKeyframe(0.86, duration: 0.18)
                CubicKeyframe(1.4, duration: 0.27)
                CubicKeyframe(1.25, duration: 0.18)
                CubicKeyframe(1.3, duration: 0.27)
                LinearKeyframe(1.3, duration: 1)
                SpringKeyframe(1, duration: 0.5, spring: .bouncy)
            }
            KeyframeTrack(\.scaleY) {
                CubicKeyframe(0.8, duration: 0.18)
                CubicKeyframe(1.4, duration: 0.27)
                CubicKeyframe(1.25, duration: 0.18)
                CubicKeyframe(1.3, duration: 0.27)
                LinearKeyframe(1.3, duration: 1)
                SpringKeyframe(1, duration: 0.5, spring: .bouncy)
            }
            KeyframeTrack(\.rotation) {
                LinearKeyframe(0, duration: 0.18)
                CubicKeyframe(-8, duration: 0.27)
                CubicKeyframe(5, duration: 0.18)
                CubicKeyframe(0, duration: 0.27)
            }
        }
    }
}
