//
//  SpinningCoin.swift
//  Matcha
//

import SwiftUI

/// A coin turned about its vertical axis, showing its back past a quarter turn and a gold edge while it turns.
struct SpinningCoin: View, Animatable {
    let badge: ListBadge
    let engraving: String
    var isEarned = true
    /// Degrees about the vertical axis; 0 shows the front.
    var angle: Double
    /// Where the shine bar is across the face, from -1 (off the left) to 1 (off the right).
    var shine = -1.0

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(angle, shine) }
        set {
            angle = newValue.first
            shine = newValue.second
        }
    }

    var body: some View {
        let radians = angle * .pi / 180
        let showsBack = cos(radians) < 0
        ZStack {
            ForEach(1...6, id: \.self) { depth in
                Circle()
                    .fill(Self.edge)
                    .scaleEffect(0.95)
                    .rotation3DEffect(.degrees(angle), axis: (0, 1, 0), perspective: 0.3)
                    .offset(x: -sin(radians) * Double(depth))
            }
            if showsBack {
                BadgeCoinBack(engraving: engraving)
                    .rotation3DEffect(.degrees(angle + 180), axis: (0, 1, 0), perspective: 0.3)
            } else {
                BadgeCoin(badge: badge, isEarned: isEarned)
                    .overlay { shineBar }
                    .rotation3DEffect(.degrees(angle), axis: (0, 1, 0), perspective: 0.3)
            }
        }
        .accessibilityHidden(true)
    }

    private static let edge = Color(red: 0.663, green: 0.471, blue: 0.122)

    private var shineBar: some View {
        Rectangle()
            .fill(.white.opacity(0.75))
            .frame(width: 42)
            .scaleEffect(y: 1.6)
            .rotationEffect(.degrees(25))
            .visualEffect { content, proxy in
                content.offset(x: shine * proxy.size.width)
            }
            .mask { Circle().scaleEffect(0.95) }
            .opacity(abs(shine) < 1 ? 1 : 0)
    }
}
