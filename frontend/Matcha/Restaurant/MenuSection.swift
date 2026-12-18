//
//  MenuSection.swift
//  Matcha
//

import SwiftUI

struct MenuSection: View {
    let photoURLs: [URL]
    let transition: Namespace.ID
    let onOpen: (Int) -> Void

    @ScaledMetric(relativeTo: .body) private var width = 120.0

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: .space300) {
                ForEach(photoURLs.indices, id: \.self) { index in
                    Button {
                        onOpen(index)
                    } label: {
                        Color.v2Subtle
                            .frame(width: width, height: width * 4 / 3)
                            .overlay { RemotePhoto(url: photoURLs[index], size: .medium) }
                            .clipShape(.rect(cornerRadius: .radius300))
                    }
                    .buttonStyle(.plain)
                    .matchedTransitionSource(id: PhotoViewerItem.menu(index), in: transition)
                    .accessibilityLabel(
                        Text(
                            "Menu page \(index + 1) of \(photoURLs.count)",
                            comment: "Restaurant detail: VoiceOver label of a photo of the menu, e.g. Menu page 1 of 4"
                        )
                    )
                    .accessibilityHint(
                        Text(
                            "Opens full screen",
                            comment: "Restaurant detail: VoiceOver hint on a photo that opens the photo viewer"
                        ))
                }
            }
            .padding(.horizontal, .screenMargin)
        }
        .scrollIndicators(.hidden)
    }
}

#Preview {
    @Previewable @Namespace var transition
    MenuSection(photoURLs: [], transition: transition, onOpen: NoAction.run)
}
