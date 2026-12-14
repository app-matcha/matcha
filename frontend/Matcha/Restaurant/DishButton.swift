//
//  DishButton.swift
//  Matcha
//

import SwiftUI

struct DishButton: View {
    let dish: Dish
    let onSelect: (Dish) -> Void

    var body: some View {
        if dish.photo != nil || dish.photoURL != nil {
            Button {
                onSelect(dish)
            } label: {
                DishCard(dish: dish)
            }
            .buttonStyle(.plain)
        } else {
            DishCard(dish: dish)
        }
    }
}
