//
//  SavedSearchResults.swift
//  Matcha
//

import SwiftUI

struct SavedSearchResults: View {
    let restaurants: [Restaurant]
    let searchText: String
    let onRemove: (Restaurant.ID) -> Void

    var body: some View {
        if restaurants.isEmpty {
            ContentUnavailableView.search(text: searchText)
        } else {
            List {
                Text("\(restaurants.count) saved places", comment: "Saved search: number of matching saved places")
                    .font(.matchaLabel)
                    .foregroundStyle(.v2Text2)
                    .listRowSeparator(.hidden)

                ForEach(restaurants) { restaurant in
                    NavigationLink(value: RestaurantRoute(restaurantID: restaurant.id)) {
                        RestaurantRow(restaurant: restaurant)
                    }
                    .swipeActions {
                        RemoveFromSavedButton { onRemove(restaurant.id) }
                    }
                    .contextMenu {
                        RemoveFromSavedButton { onRemove(restaurant.id) }
                    }
                }
            }
            .listStyle(.plain)
        }
    }
}

#Preview {
    NavigationStack {
        SavedSearchResults(restaurants: Array(SampleData.restaurants.prefix(2)), searchText: "ramen") { _ in }
    }
}
