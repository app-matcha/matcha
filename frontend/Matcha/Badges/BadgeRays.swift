//
//  BadgeRays.swift
//  Matcha
//

import SwiftUI

/// Golden sun rays behind a newly earned badge: a thin stripe every 18 degrees, fading out from the middle.
struct BadgeRays: View {
    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = max(size.width, size.height)
            for index in 0..<20 {
                let start = Angle.degrees(Double(index) * 18 - 90)
                var wedge = Path()
                wedge.move(to: center)
                wedge.addArc(
                    center: center, radius: radius, startAngle: start, endAngle: start + .degrees(6), clockwise: false
                )
                wedge.closeSubpath()
                context.fill(wedge, with: .color(.v2Butter.opacity(0.2)))
            }
        }
        .mask {
            RadialGradient(
                stops: [.init(color: .black, location: 0.18), .init(color: .clear, location: 0.6)],
                center: .center,
                startRadius: 0,
                endRadius: 360
            )
        }
        .accessibilityHidden(true)
    }
}
