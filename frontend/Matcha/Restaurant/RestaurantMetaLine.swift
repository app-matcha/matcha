//
//  RestaurantMetaLine.swift
//  Matcha
//

import SwiftUI

struct RestaurantMetaLine: View {
    let restaurant: Restaurant

    var body: some View {
        let cuisine = restaurant.cuisineTags.first
        let hasPrice = restaurant.priceRange != nil || restaurant.priceLevel > 0
        HStack(spacing: .space150) {
            if let rating = restaurant.rating {
                Image(systemName: "star.fill")
                    .foregroundStyle(.v2Butter)
                    .accessibilityHidden(true)
                Text(rating, format: .number.precision(.fractionLength(1)))
                    .foregroundStyle(.v2Text)
                    .accessibilityLabel(
                        Text(
                            "Rated \(rating, format: .number.precision(.fractionLength(1))) out of 5",
                            comment: "Restaurant detail: VoiceOver label of the rating, e.g. Rated 4.5 out of 5"
                        ))
                if cuisine != nil || hasPrice { Separator() }
            }
            if let cuisine {
                Text(verbatim: cuisine)
                if hasPrice { Separator() }
            }
            if let priceRange = restaurant.priceRange {
                Text("\(priceRange) per person", comment: "Restaurant detail: price range per person, e.g. €15–20")
            } else if let spoken = restaurant.spokenPriceLevel {
                Text(verbatim: String(repeating: "€", count: restaurant.priceLevel))
                    .accessibilityLabel(Text(verbatim: spoken))
            }
        }
        .font(.matchaBody)
        .foregroundStyle(.v2Text2)
        .accessibilityElement(children: .combine)
    }

    private struct Separator: View {
        var body: some View {
            Text(verbatim: "·")
                .accessibilityHidden(true)
        }
    }
}
