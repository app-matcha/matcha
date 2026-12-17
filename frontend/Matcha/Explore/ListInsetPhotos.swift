//
//  ListInsetPhotos.swift
//  Matcha
//

import DeveloperToolsSupport
import SwiftUI

/// One rounded photo, or two side by side, under a place's name on a list page.
struct ListInsetPhotos: View {
    let photos: [ImageResource]
    let isVisited: Bool

    @ScaledMetric(relativeTo: .largeTitle) private var height = 210.0

    var body: some View {
        HStack(spacing: 10) {
            ForEach(photos.enumerated(), id: \.offset) { _, photo in
                Color.v2Subtle
                    .frame(maxWidth: .infinity)
                    .frame(height: height)
                    .overlay {
                        Image(photo)
                            .resizable()
                            .scaledToFill()
                    }
                    .clipShape(.rect(cornerRadius: 20))
            }
        }
        .overlay(alignment: .topTrailing) {
            if isVisited { VisitedChip() }
        }
        .accessibilityHidden(!isVisited)
    }
}
