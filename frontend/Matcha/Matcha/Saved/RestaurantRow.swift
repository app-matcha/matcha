//
//  RestaurantRow.swift
//  Matcha
//

import SwiftUI

struct RestaurantRow: View {
    let restaurant: Restaurant

    @ScaledMetric(relativeTo: .body) private var photoSize = 64.0

    private var subtitle: String {
        let price = String(repeating: "€", count: restaurant.priceLevel)
        let distance = restaurant.distance.formatted(.measurement(width: .abbreviated, usage: .asProvided))
        return "\(String(localized: restaurant.cuisine)) · \(price) · \(distance)"
    }

    var body: some View {
        HStack {
            if let photo = restaurant.photos.first {
                Image(photo)
                    .resizable()
                    .scaledToFill()
                    .frame(width: photoSize, height: photoSize)
                    .clipShape(.rect(cornerRadius: 12))
                    .accessibilityHidden(true)
            }

            VStack(alignment: .leading) {
                Text(verbatim: restaurant.name)
                    .font(.matchaTitleSmall)
                    .foregroundStyle(.v2Text)
                Text(verbatim: subtitle)
                    .font(.matchaLabelSmall)
                    .foregroundStyle(.v2Text2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            TasteRing(percent: restaurant.tasteFit, size: .small)
        }
    }
}

#Preview {
    if let restaurant = SampleData.restaurants.first {
        RestaurantRow(restaurant: restaurant)
            .padding()
    }
}
