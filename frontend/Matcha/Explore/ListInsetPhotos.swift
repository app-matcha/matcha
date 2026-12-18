//
//  ListInsetPhotos.swift
//  Matcha
//

import SwiftUI

/// One rounded photo, or two side by side, under a place's name on a list page.
struct ListInsetPhotos: View {
    /// Empty shows one placeholder.
    let photos: [URL]
    let isVisited: Bool

    @ScaledMetric(relativeTo: .largeTitle) private var height = 210.0

    var body: some View {
        HStack(spacing: 10) {
            ForEach((photos.isEmpty ? [nil] : photos.map(Optional.some)).enumerated(), id: \.offset) { _, photo in
                Color.v2Subtle
                    .frame(maxWidth: .infinity)
                    .frame(height: height)
                    .overlay { ListPhoto(url: photo, size: photos.count > 1 ? .medium : .large) }
                    .clipShape(.rect(cornerRadius: 20))
                    .contentShape(.rect(cornerRadius: 20))
            }
        }
        .overlay(alignment: .topTrailing) {
            if isVisited { VisitedChip() }
        }
    }
}
