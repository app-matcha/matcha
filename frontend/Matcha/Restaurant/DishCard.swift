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
                .frame(height: 112)
                .overlay {
                    Image(dish.photo)
                        .resizable()
                        .scaledToFill()
                }
                .clipShape(.rect(cornerRadius: 16))
                .accessibilityHidden(true)
            Text(dish.name)
                .font(.matchaLabel)
                .foregroundStyle(.v2Text)
                .lineLimit(2)
            Text(dish.price, format: .currency(code: "EUR").precision(.fractionLength(0)))
                .font(.matchaCaption)
                .foregroundStyle(.v2Text2)
        }
        .frame(width: 148, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    DishCard(dish: SampleData.restaurants[0].dishes[0])
        .padding()
}

#Preview("Dark") {
    DishCard(dish: SampleData.restaurants[0].dishes[0])
        .padding()
        .preferredColorScheme(.dark)
}
