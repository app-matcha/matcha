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
        ZStack {
            Circle()
                .fill(Self.gold)
            Circle()
                .fill(EllipticalGradient(colors: [badge.face, badge.face, badge.lip], center: .center))
                .scaleEffect(0.82)
            Image(badge.art)
                .resizable()
                .scaledToFit()
                .scaleEffect(0.62)
            Circle()
                .trim(from: 0.55, to: 0.8)
                .stroke(.white.opacity(0.4), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .scaleEffect(0.7)
        }
        .aspectRatio(1, contentMode: .fit)
        .saturation(isEarned ? 1 : 0)
        .opacity(isEarned ? 1 : 0.55)
        .accessibilityHidden(true)
    }

    private static let gold = LinearGradient(
        colors: [
            Color(red: 0.98, green: 0.85, blue: 0.45),
            Color(red: 0.84, green: 0.6, blue: 0.2),
            Color(red: 0.97, green: 0.79, blue: 0.37)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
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
