//
//  SavedGrid.swift
//  Matcha
//

import SwiftUI

struct SavedGrid: View {
    let isLoading: Bool
    let restaurants: [Restaurant]

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible()), count: dynamicTypeSize.isAccessibilitySize ? 1 : 2)
    }

    var body: some View {
        LazyVGrid(columns: columns, alignment: .leading) {
            if isLoading {
                ForEach(SampleData.restaurants.prefix(4)) { restaurant in
                    SavedRestaurantCard(restaurant: restaurant)
                        .redacted(reason: .placeholder)
                        .allowsHitTesting(false)
                }
            } else {
                ForEach(restaurants) { restaurant in
                    NavigationLink(value: RestaurantRoute(restaurantID: restaurant.id)) {
                        SavedRestaurantCard(restaurant: restaurant)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .id(isLoading)
    }
}

#Preview {
    NavigationStack {
        SavedGrid(isLoading: false, restaurants: SampleData.restaurants)
            .padding()
    }
}
