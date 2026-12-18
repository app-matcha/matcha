//
//  DishCard.swift
//  Matcha
//

import SwiftUI

struct DishCard: View {
    let dish: Dish

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Color.v2Subtle
                .aspectRatio(1, contentMode: .fit)
                .overlay { DishPhoto(dish: dish, size: .medium) }
                .clipShape(.rect(cornerRadius: 24))
                .accessibilityHidden(true)
            Text(dish.name)
                .font(.matchaBodyStrong)
                .foregroundStyle(.v2Text)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    DishCard(dish: SampleData.restaurants[0].dishes[0])
        .frame(width: 140)
        .padding()
}

#Preview("Dark") {
    DishCard(dish: SampleData.restaurants[0].dishes[0])
        .frame(width: 140)
        .padding()
        .preferredColorScheme(.dark)
}
