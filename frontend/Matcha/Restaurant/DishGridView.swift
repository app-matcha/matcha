//
//  DishGridView.swift
//  Matcha
//

import SwiftUI

struct DishGridView: View {
    let restaurant: Restaurant
    let transition: Namespace.ID
    let onSelect: (Dish) -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let columns = Array(
            repeating: GridItem(.flexible(), spacing: .space400, alignment: .top),
            count: dynamicTypeSize.isAccessibilitySize ? 1 : 2
        )
        ScrollView {
            LazyVGrid(columns: columns, spacing: .space600) {
                ForEach(restaurant.dishes) { dish in
                    DishButton(dish: dish, transition: transition, onSelect: onSelect)
                }
            }
            .padding(.horizontal, .screenMargin)
        }
        .background(.v2Bg)
        .navigationTitle(Text("What to order", comment: "Restaurant detail: section title"))
        .navigationBarTitleDisplayMode(.large)
    }
}

#if DEBUG
    #Preview {
        @Previewable @Namespace var transition
        NavigationStack {
            DishGridView(restaurant: SampleData.restaurants[0], transition: transition, onSelect: NoAction.run)
        }
    }
#endif
