//
//  BadgeCoin.swift
//  Matcha
//

import SwiftUI

/// A list's badge: a gold coin with the list's art on a face in its colour. Locked coins are grey.
struct BadgeCoin: View {
    let badge: ListBadge
    var isEarned = true

    var body: some View {
        Canvas { context, size in
            let unit = min(size.width, size.height) / 160
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let disc = { (radius: Double) in
                Path(
                    ellipseIn: CGRect(
                        x: center.x - radius * unit, y: center.y - radius * unit,
                        width: radius * 2 * unit, height: radius * 2 * unit))
            }
            context.fill(
                disc(76),
                with: .linearGradient(
                    Gradient(colors: [Self.goldLight, Self.gold, Self.goldDark]),
                    startPoint: CGPoint(x: center.x - 76 * unit, y: center.y - 76 * unit),
                    endPoint: CGPoint(x: center.x + 76 * unit, y: center.y + 76 * unit)
                ))
            context.fill(disc(68), with: .color(Self.goldShadow.opacity(0.35)))
            context.fill(disc(64), with: .color(badge.face))
            context.stroke(disc(56), with: .color(badge.face.mix(with: .white, by: 0.3)), lineWidth: 4 * unit)
            context.fill(disc(51), with: .color(badge.face.mix(with: .white, by: 0.12)))
            let art = 132 * unit
            context.draw(
                context.resolve(Image(badge.art)),
                in: CGRect(x: center.x - art / 2, y: center.y - art / 2, width: art, height: art)
            )
            context.clip(to: disc(76))
            context.translateBy(x: center.x - 24 * unit, y: center.y - 40 * unit)
            context.rotate(by: .degrees(-28))
            context.fill(
                Path(ellipseIn: CGRect(x: -46 * unit, y: -22 * unit, width: 92 * unit, height: 44 * unit)),
                with: .color(.white.opacity(0.28))
            )
        }
        .aspectRatio(1, contentMode: .fit)
        .saturation(isEarned ? 1 : 0)
        .overlay {
            if !isEarned {
                Circle()
                    .fill(.white.opacity(0.45))
                    .scaleEffect(0.95)
            }
        }
        .accessibilityHidden(true)
    }

    static let goldLight = Color(red: 1, green: 0.878, blue: 0.541)
    static let gold = Color(red: 0.851, green: 0.643, blue: 0.255)
    static let goldDark = Color(red: 0.69, green: 0.478, blue: 0.118)
    static let goldShadow = Color(red: 0.541, green: 0.365, blue: 0.071)
}

#Preview("Light") {
    HStack {
        BadgeCoin(badge: SampleData.lists[0].badge)
        BadgeCoin(badge: SampleData.lists[1].badge, isEarned: false)
    }
    .frame(height: 120)
    .padding()
    .background(.v2Bg)
}

#Preview("Dark") {
    HStack {
        BadgeCoin(badge: SampleData.lists[3].badge)
        BadgeCoin(badge: SampleData.lists[4].badge, isEarned: false)
    }
    .frame(height: 120)
    .padding()
    .background(.v2Bg)
    .preferredColorScheme(.dark)
}
