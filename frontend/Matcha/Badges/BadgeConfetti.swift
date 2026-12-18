//
//  BadgeConfetti.swift
//  Matcha
//

import SwiftUI

/// Paper confetti thrown out from the middle of the view when a badge is earned.
struct BadgeConfetti: View {
    let start: Date
    var count = 170

    var body: some View {
        TimelineView(.animation(paused: Date.now.timeIntervalSince(start) > Self.lifetime)) { timeline in
            Canvas { context, size in
                let frames = timeline.date.timeIntervalSince(start) * 60
                guard frames >= 0, frames < Self.lifetime * 60 else { return }
                for index in 0..<count {
                    draw(index, frames: frames, in: &context, size: size)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private static let lifetime = 4.0
    private static let colors: [Color] = [.v2Primary, .v2Matcha, .v2Butter, .v2Sky, .v2Tangerine, .v2Grape]

    private func draw(_ index: Int, frames: Double, in context: inout GraphicsContext, size: CGSize) {
        var seed = UInt64(index + 1) &* 0x9E37_79B9_7F4A_7C15
        func random() -> Double {
            seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Double(seed >> 11) / Double(1 << 53)
        }
        let direction = random() * 2 * .pi
        let speed = 6 + random() * 12
        let drag = 0.985
        let speedX = cos(direction) * speed
        let speedY = sin(direction) * speed - 5
        let originX = size.width / 2 + speedX * (1 - pow(drag, frames)) / (1 - drag)
        let originY = size.height / 2 + speedY * frames + 0.275 * frames * (frames + 1) / 2
        guard originY < size.height + 20 else { return }
        let width = 5 + random() * 5
        let height = 3 + random() * 4
        let spin = random() * 6 + (random() - 0.5) * 0.4 * frames
        var piece = context
        piece.translateBy(x: originX, y: originY)
        piece.rotate(by: .radians(spin))
        piece.scaleBy(x: 1, y: cos(frames / 6))
        piece.fill(
            Path(CGRect(x: -width / 2, y: -height / 2, width: width, height: height)),
            with: .color(Self.colors[index % Self.colors.count])
        )
    }
}
