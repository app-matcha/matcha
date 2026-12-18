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
            .overlay { ListPhoto(url: place.photos.first) }
            .overlay(alignment: .bottomLeading) {
                if rank != nil || place.tag != nil {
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
                    .padding(.bottom, .space300)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background { PhotoScrim() }
                }
            }
            .overlay(alignment: .topTrailing) {
                if isVisited { VisitedChip() }
            }
            .clipped()
            .contentShape(.rect)
    }
}
