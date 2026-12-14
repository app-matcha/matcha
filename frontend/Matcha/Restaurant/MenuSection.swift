//
//  MenuSection.swift
//  Matcha
//

import SwiftUI

struct MenuSection: View {
    let photoURLs: [URL]
    let menuURL: URL?

    @Environment(\.openURL) private var openURL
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
                if let menuURL {
                    Button {
                        openURL(menuURL)
                    } label: {
                        VStack(spacing: 8) {
                            Image(systemName: "arrow.right")
                                .accessibilityHidden(true)
                            Text("See the full menu", comment: "Restaurant detail: opens the restaurant's menu page")
                                .multilineTextAlignment(.center)
                        }
                        .font(.matchaBodyStrong)
                        .foregroundStyle(.v2SkyText)
                        .padding()
                        .frame(width: width * 1.25, height: width * 4 / 3)
                        .background(.v2Subtle, in: .rect(cornerRadius: 16))
                        .overlay { RoundedRectangle(cornerRadius: 16).strokeBorder(.v2Line, lineWidth: 2) }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, .screenMargin)
        }
        .scrollIndicators(.hidden)
    }
}

#Preview {
    MenuSection(photoURLs: [], menuURL: URL(string: "https://example.com/menu"))
}
