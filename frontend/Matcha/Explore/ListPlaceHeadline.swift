//
//  ListPlaceHeadline.swift
//  Matcha
//

import SwiftUI

/// A place's name on a list page, with its rank or tag; tapping it opens the restaurant page.
struct ListPlaceHeadline: View {
    let place: ListPlace
    let rank: Int?
    let showsTag: Bool

    var body: some View {
        NavigationLink(value: RestaurantRoute(restaurantID: place.restaurantID)) {
            HStack(alignment: .center, spacing: 12) {
                if let rank {
                    Text(rank, format: .number)
                        .font(.matchaRank)
                        .foregroundStyle(.v2Primary)
                }
                VStack(alignment: .leading, spacing: 2) {
                    if showsTag, let tag = place.tag {
                        Text(verbatim: tag)
                            .font(.matchaKicker)
                            .textCase(.uppercase)
                            .tracking(1.4)
                            .foregroundStyle(.v2PrimaryText)
                    }
                    Text(verbatim: place.name)
                        .font(.matchaTitle)
                        .foregroundStyle(.v2Text)
                    Text(verbatim: place.metaLine)
                        .font(.matchaCaption)
                        .foregroundStyle(.v2Text2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.forward")
                    .font(.matchaLabel)
                    .foregroundStyle(.v2Text3)
                    .accessibilityHidden(true)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}
