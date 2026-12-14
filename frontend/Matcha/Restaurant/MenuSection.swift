//
//  MenuSection.swift
//  Matcha
//

import SwiftUI

struct MenuSection: View {
    let photoURLs: [URL]

    @ScaledMetric(relativeTo: .body) private var width = 120.0

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 12) {
                ForEach(photoURLs, id: \.self) { url in
                    Color.v2Subtle
                        .frame(width: width, height: width * 4 / 3)
                        .overlay { RemotePhoto(url: url) }
                        .clipShape(.rect(cornerRadius: 12))
                        .accessibilityLabel(Text(
                            "Menu photo",
                            comment: "Restaurant detail: VoiceOver label for a photo of the menu"
                        ))
                }
            }
            .padding(.horizontal, .screenMargin)
        }
        .scrollIndicators(.hidden)
    }
}

#Preview {
    MenuSection(photoURLs: [])
}
