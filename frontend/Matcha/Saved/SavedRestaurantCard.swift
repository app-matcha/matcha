//
//  SavedRestaurantCard.swift
//  Matcha
//

import SwiftUI

struct SavedRestaurantCard: View {
    let restaurant: Restaurant

    @Environment(\.redactionReasons) private var redactionReasons

    private var caption: String {
        [restaurant.cuisineTags.first, restaurant.neighbourhood]
            .compactMap(\.self)
            .filter { !$0.isEmpty }
            .joined(separator: " · ")
    }

    var body: some View {
        VStack(alignment: .leading) {
            Color.v2Subtle
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    if redactionReasons.isEmpty {
                        RestaurantPhoto(restaurant: restaurant, size: .medium)
                    }
                }
                .clipShape(.rect(cornerRadius: .radius500))
                // NOTE: clipping only trims the drawing; without this the filled photo's taps reach the chips above.
                .contentShape(.rect(cornerRadius: .radius500))
                .accessibilityHidden(true)

            // Two lines are always reserved so a long name can't shift this card against its neighbour.
            Text(verbatim: restaurant.name)
                .font(.matchaTitleSmall)
                .foregroundStyle(.v2Text)
                .lineLimit(2, reservesSpace: true)

            Text(verbatim: caption)
                .font(.matchaLabelSmall)
                .foregroundStyle(.v2Text2)
                .lineLimit(1)
        }
    }
}

#if DEBUG
    #Preview {
        if let restaurant = SampleData.restaurants.first {
            SavedRestaurantCard(restaurant: restaurant)
                .padding()
        }
    }
#endif
