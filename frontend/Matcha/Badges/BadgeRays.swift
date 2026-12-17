//
//  BadgeRays.swift
//  Matcha
//

import SwiftUI

/// Soft sun rays behind a newly earned badge.
struct BadgeRays: View {
    private let count = 16

    var body: some View {
        ZStack {
            ForEach(0..<count, id: \.self) { index in
                RayShape()
                    .fill(.v2Butter.opacity(0.35))
                    .rotationEffect(.degrees(Double(index) / Double(count) * 360))
            }
        }
        .mask(RadialGradient(colors: [.black, .clear], center: .center, startRadius: 0, endRadius: 260))
        .accessibilityHidden(true)
    }

    private nonisolated struct RayShape: Shape {
        func path(in rect: CGRect) -> Path {
            Path { path in
                path.move(to: CGPoint(x: rect.midX, y: rect.midY))
                path.addLine(to: CGPoint(x: rect.midX - rect.width * 0.06, y: rect.minY))
                path.addLine(to: CGPoint(x: rect.midX + rect.width * 0.06, y: rect.minY))
                path.closeSubpath()
            }
        }
    }
}
