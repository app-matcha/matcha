//
//  BadgeRing.swift
//  Matcha
//

import SwiftUI

/// The ring around a coin being earned: one segment per place, filling as each is replayed, then closing whole.
struct BadgeRing: View {
    let count: Int
    let filled: Int
    let isClosed: Bool

    var body: some View {
        ZStack {
            ForEach(0..<count, id: \.self) { index in
                segment(index)
                    .stroke(.v2Subtle, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                segment(index)
                    .trim(from: 0, to: index < filled ? 1 : 0)
                    .stroke(.v2Matcha, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .animation(.easeOut(duration: 0.38), value: filled)
            }
            Circle()
                .stroke(.v2Matcha, lineWidth: 10)
                .opacity(isClosed ? 1 : 0)
                .animation(.easeOut(duration: 0.26), value: isClosed)
        }
        .accessibilityHidden(true)
    }

    /// Segment `index` is centred on its place's photo, with a small gap either side.
    private func segment(_ index: Int) -> Arc {
        let step = 360 / Double(max(count, 1))
        let gap = min(6, step / 6)
        let middle = Self.angle(of: index, count: count)
        return Arc(start: .degrees(middle - step / 2 + gap), end: .degrees(middle + step / 2 - gap))
    }

    /// The last place sits at the bottom and the others go round anticlockwise from it.
    static func angle(of index: Int, count: Int) -> Double {
        90 + Double(index - (count - 1)) * 360 / Double(max(count, 1))
    }

    private nonisolated struct Arc: Shape {
        let start: Angle
        let end: Angle

        func path(in rect: CGRect) -> Path {
            Path { path in
                path.addArc(
                    center: CGPoint(x: rect.midX, y: rect.midY),
                    radius: min(rect.width, rect.height) / 2,
                    startAngle: start,
                    endAngle: end,
                    clockwise: false
                )
            }
        }
    }
}
