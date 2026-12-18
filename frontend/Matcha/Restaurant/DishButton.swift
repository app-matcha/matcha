//
//  DishButton.swift
//  Matcha
//

import SwiftUI

struct DishButton: View {
    let dish: Dish
    let transition: Namespace.ID
    let onSelect: (Dish) -> Void

    var body: some View {
        if dish.photo != nil || dish.photoURL != nil {
            Button {
                onSelect(dish)
            } label: {
                DishCard(dish: dish)
            }
            .buttonStyle(.plain)
            .matchedTransitionSource(id: PhotoViewerItem.dish(dish.id), in: transition)
            .accessibilityHint(
                Text(
                    "Opens full screen",
                    comment: "Restaurant detail: VoiceOver hint on a photo that opens the photo viewer"
                ))
        } else {
            DishCard(dish: dish)
        }
    }
}
