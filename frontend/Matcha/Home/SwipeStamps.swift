//
//  SwipeStamps.swift
//  Matcha
//

import SwiftUI

/// The LIKE, SKIP and SAVE stamps over the top card, each faded in by how far the drag has gone that way.
struct SwipeStamps: View {
    let insets: EdgeInsets
    let like: Double
    let skip: Double
    let save: Double

    var body: some View {
        ZStack {
            SwipeStamp(title: Text("LIKE", comment: "Home card: stamp, dragging right"), color: .v2Primary, angle: -12)
                .opacity(like)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            SwipeStamp(title: Text("SKIP", comment: "Home card: stamp while dragging left"), color: .v2On, angle: 12)
                .opacity(skip)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            SwipeStamp(title: Text("SAVE", comment: "Home card: stamp while dragging up"), color: .v2Sky, angle: 0)
                .opacity(save)
        }
        .padding(.horizontal, .screenMargin)
        .padding(.top, insets.top + .space1200)
        .padding(.bottom, insets.bottom + .space1200)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

struct SwipeStamp: View {
    let title: Text
    let color: Color
    let angle: Double

    var body: some View {
        title
            .font(.matchaTitle)
            .tracking(2)
            .foregroundStyle(color)
            .padding(.horizontal, .space300)
            .padding(.vertical, .space100)
            .overlay { RoundedRectangle(cornerRadius: .radius300).strokeBorder(color, lineWidth: 4) }
            .rotationEffect(.degrees(angle))
    }
}
