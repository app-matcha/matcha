//
//  BadgeFlight.swift
//  Matcha
//

import SwiftUI

/// The coin arcing down and shrinking into the Profile tab after "View badges".
struct BadgeFlight: View {
    let badge: ListBadge
    let engraving: String
    let angle: Double

    var body: some View {
        SpinningCoin(badge: badge, engraving: engraving, angle: angle)
            .keyframeAnimator(initialValue: Pose(), repeating: false) { view, pose in
                view
                    .scaleEffect(pose.scale)
                    .rotationEffect(.degrees(pose.rotation))
                    .offset(pose.offset)
                    .opacity(pose.opacity)
            } keyframes: { _ in
                KeyframeTrack(\.offset) {
                    LinearKeyframe(.zero, duration: 0.35)
                    CubicKeyframe(CGSize(width: 45, height: -2), duration: 0.34)
                    CubicKeyframe(CGSize(width: 128, height: 442), duration: 0.41)
                }
                KeyframeTrack(\.scale) {
                    LinearKeyframe(1, duration: 0.35)
                    CubicKeyframe(0.7, duration: 0.34)
                    CubicKeyframe(0.12, duration: 0.41)
                }
                KeyframeTrack(\.rotation) {
                    LinearKeyframe(0, duration: 0.35)
                    CubicKeyframe(-20, duration: 0.34)
                    CubicKeyframe(-40, duration: 0.41)
                }
                KeyframeTrack(\.opacity) {
                    LinearKeyframe(1, duration: 1.09)
                    LinearKeyframe(0, duration: 0.12)
                }
            }
            .allowsHitTesting(false)
    }

    private struct Pose {
        var offset = CGSize.zero
        var scale = 1.0
        var rotation = 0.0
        var opacity = 1.0
    }
}
