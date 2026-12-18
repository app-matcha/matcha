//
//  RestaurantSaveButton.swift
//  Matcha
//

import SwiftUI

/// The bookmark in a restaurant page's toolbar, filled once the place is saved.
struct RestaurantSaveButton: View {
    let restaurantID: Restaurant.ID

    @Environment(SavedStore.self) private var savedStore

    var body: some View {
        let isSaved = savedStore.isSaved(restaurantID)
        Button {
            savedStore.toggle(restaurantID)
        } label: {
            Label {
                if isSaved {
                    Text("Saved", comment: "Restaurant detail: save button label once saved")
                } else {
                    Text("Save", comment: "Restaurant detail: VoiceOver label of the save button")
                }
            } icon: {
                Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
            }
        }
        .tint(isSaved ? .v2Primary : nil)
        .accessibilityAddTraits(isSaved ? .isSelected : [])
    }
}
