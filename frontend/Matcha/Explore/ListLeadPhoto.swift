//
//  ListLeadPhoto.swift
//  Matcha
//

import SwiftUI

/// A full-width photo with the place's rank or tag on it in big type.
struct ListLeadPhoto: View {
    let place: ListPlace
    let rank: Int?
    let isVisited: Bool

    @ScaledMetric(relativeTo: .largeTitle) private var height = 260.0

    var body: some View {
        Color.v2Subtle
            .frame(height: height)
            .overlay {
                if let photo = place.photos.first {
                    Image(photo)
                        .resizable()
                        .scaledToFill()
                }
            }
            .overlay(PhotoScrim())
            .overlay(alignment: .bottomLeading) {
                Group {
                    if let rank {
                        Text(rank, format: .number)
                            .font(.matchaRank)
                    } else if let tag = place.tag {
                        Text(verbatim: tag)
                            .font(.matchaDisplay)
                    }
                }
                .foregroundStyle(.white)
                .padding(.horizontal, .screenMargin)
                .padding(.bottom, 12)
            }
            .overlay(alignment: .topTrailing) {
                if isVisited { VisitedChip() }
            }
            .clipped()
            .accessibilityElement(children: .combine)
    }
}
