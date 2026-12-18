//
//  ListPlaceHeadline.swift
//  Matcha
//

import SwiftUI

/// A place's name on a list page, with its rank or tag; tapping it opens the restaurant page.
struct ListPlaceHeadline: View {
    let place: ListPlace
    let rank: Int?
    /// A lead place shows its rank or tag on the photo above instead, so here only VoiceOver reads them.
    let isLead: Bool
    let isVisited: Bool

    var body: some View {
        NavigationLink(value: RestaurantRoute(restaurantID: place.restaurantID)) {
            HStack(alignment: .center, spacing: .space300) {
                if !isLead, let rank {
                    Text(rank, format: .number)
                        .font(.matchaRank)
                        .foregroundStyle(.v2Primary)
                }
                VStack(alignment: .leading, spacing: .space050) {
                    if !isLead, let tag = place.tag {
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
                        .accessibilityLabel(Text(verbatim: place.spokenMetaLine))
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
        .accessibilityValue(Text(verbatim: spokenDetails))
        .accessibilityAddTraits(.isHeader)
    }

    private var spokenDetails: String {
        var parts: [String] = []
        if isLead, let rank {
            parts.append(String(localized: "Number \(rank)", comment: "VoiceOver: a place's rank on a ranked list"))
        } else if isLead, let tag = place.tag {
            parts.append(tag)
        }
        if isVisited {
            parts.append(
                String(
                    localized: "Visited",
                    comment: "VoiceOver: after a place on a list the user has been to"
                ))
        }
        return parts.joined(separator: ", ")
    }
}
