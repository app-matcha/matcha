//
//  DishCard.swift
//  Matcha
//

import SwiftUI

struct DishCard: View {
    let dish: Dish

    @ScaledMetric(relativeTo: .body) private var side = 140.0

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Color.v2Subtle
                .frame(width: side, height: side)
                .overlay {
                    if let photo = dish.photo {
                        Image(photo)
                            .resizable()
                            .scaledToFill()
                    } else if let url = dish.photoURL {
                        RemotePhoto(url: url)
                    }
                }
                .clipShape(.rect(cornerRadius: 24))
                .accessibilityHidden(true)
            Text(dish.name)
                .font(.matchaBodyStrong)
                .foregroundStyle(.v2Text)
                .lineLimit(2)
        }
        .frame(width: side, alignment: .leading)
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
