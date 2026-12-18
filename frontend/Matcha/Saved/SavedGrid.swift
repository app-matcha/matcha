//
//  SavedGrid.swift
//  Matcha
//

import SwiftUI

struct SavedGrid: View {
    let isLoading: Bool
    let restaurants: [Restaurant]
    let onRemove: (Restaurant.ID) -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible()), count: dynamicTypeSize.isAccessibilitySize ? 1 : 2)
    }

    var body: some View {
        LazyVGrid(columns: columns, alignment: .leading) {
            if isLoading {
                ForEach(Self.placeholders) { restaurant in
                    SavedRestaurantCard(restaurant: restaurant)
                        .redacted(reason: .placeholder)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            } else {
                ForEach(restaurants) { restaurant in
                    NavigationLink(value: RestaurantRoute(restaurantID: restaurant.id)) {
                        SavedRestaurantCard(restaurant: restaurant)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        RemoveFromSavedButton { onRemove(restaurant.id) }
                    }
                }
            }
        }
        .id(isLoading)
        .accessibilityElement(children: isLoading ? .ignore : .contain)
        .accessibilityLabel(
            Text("Loading saved places", comment: "Saved tab: VoiceOver label while the saved places load"),
            isEnabled: isLoading
        )
    }

    private static let placeholders = (1...4).map { Restaurant.placeholder(id: "placeholder-\($0)") }
}

#if DEBUG
    #Preview {
        NavigationStack {
            SavedGrid(isLoading: false, restaurants: SampleData.restaurants, onRemove: NoAction.run)
                .padding()
        }
    }
#endif
