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
                Section {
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
                } header: {
                    Text("\(restaurants.count) saved places", comment: "Saved search: number of matching saved places")
                }
            }
            .listStyle(.plain)
        }
    }
}

#if DEBUG
    #Preview {
        NavigationStack {
            SavedSearchResults(
                restaurants: Array(SampleData.restaurants.prefix(2)), searchText: "ramen", onRemove: NoAction.run)
        }
    }
#endif
