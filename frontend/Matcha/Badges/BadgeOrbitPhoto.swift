//
//  BadgeOrbitPhoto.swift
//  Matcha
//

import SwiftUI

/// One place's photo on the badge screen: it waits under the ring, flies to its slot on the orbit, and pops with the
/// ripple once the badge is earned.
struct BadgeOrbitPhoto: View {
    let url: URL
    let index: Int
    let count: Int
    let isHome: Bool
    let isFlying: Bool
    let rippleTrigger: Int
    let orbit: Double
    let drop: Double

    var body: some View {
        PlacePhoto(url: url)
            .frame(width: 62, height: 62)
            .keyframeAnimator(initialValue: 1.0, trigger: rippleTrigger) { view, scale in
                view.scaleEffect(scale)
            } keyframes: { _ in
                KeyframeTrack {
                    LinearKeyframe(1, duration: Double(index) * 0.04)
                    CubicKeyframe(1.25, duration: 0.2)
                    CubicKeyframe(1, duration: 0.2)
                }
            }
            .scaleEffect(isHome ? 1 : 1.35)
            .offset(isHome ? slot : CGSize(width: 0, height: drop))
            .opacity(isHome || isFlying ? 1 : 0)
    }

    private var slot: CGSize {
        let radians = BadgeRing.angle(of: index, count: count) * .pi / 180
        return CGSize(width: cos(radians) * orbit, height: sin(radians) * orbit)
    }
}
