//
//  RestaurantRow.swift
//  Matcha
//

import SwiftUI

struct RestaurantRow: View {
    let restaurant: Restaurant

    @ScaledMetric(relativeTo: .body) private var photoSize = 64.0

    private var subtitle: String {
        subtitle(price: String(repeating: "€", count: restaurant.priceLevel))
    }

    private var spokenSubtitle: String {
        subtitle(price: restaurant.spokenPriceLevel ?? "")
    }

    var body: some View {
        HStack {
            RestaurantPhoto(restaurant: restaurant, size: .small)
                .frame(width: photoSize, height: photoSize)
                .clipShape(.rect(cornerRadius: .radius300))
                .accessibilityHidden(true)

            VStack(alignment: .leading) {
                Text(verbatim: restaurant.name)
                    .font(.matchaTitleSmall)
                    .foregroundStyle(.v2Text)
                Text(verbatim: subtitle)
                    .font(.matchaLabelSmall)
                    .foregroundStyle(.v2Text2)
                    .accessibilityLabel(Text(verbatim: spokenSubtitle))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func subtitle(price: String) -> String {
        [String(localized: restaurant.cuisine), price, restaurant.neighbourhood]
            .filter { !$0.isEmpty }
            .joined(separator: " · ")
    }
}

#if DEBUG
    #Preview {
        if let restaurant = SampleData.restaurants.first {
            RestaurantRow(restaurant: restaurant)
                .padding()
        }
    }
#endif
