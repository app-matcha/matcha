//
//  GlassPill.swift
//  Matcha
//

import SwiftUI

struct GlassPill<Content: View>: View {
    /// False draws a dark blur instead: Liquid Glass warps under a rotation, as on a dragged Home card.
    var isGlass = true
    @ViewBuilder let content: Content

    var body: some View {
        let pill =
            content
            .foregroundStyle(.v2On)
            .environment(\.isOnPhoto, true)
            .padding(.horizontal, .space300)
            .padding(.vertical, .space150)
        if isGlass {
            pill.glassEffect(.regular.tint(.black.opacity(0.45)), in: .capsule)
        } else {
            pill.background {
                Capsule()
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
            }
        }
    }
}

#Preview("Light") {
    HStack {
        GlassPill { Label("Top rated", systemImage: "trophy.fill") }
        GlassPill { MetaLabel(.openNow) }
    }
    .font(.matchaLabelSmall)
    .padding()
    .background(Image(.photoPizza).resizable().scaledToFill())
}

#Preview("Dark") {
    HStack {
        GlassPill { Label("Top rated", systemImage: "trophy.fill") }
        GlassPill { MetaLabel(.openNow) }
    }
    .font(.matchaLabelSmall)
    .padding()
    .background(Image(.photoPizza).resizable().scaledToFill())
    .preferredColorScheme(.dark)
}
