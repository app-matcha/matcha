//
//  RestaurantCard.swift
//  Matcha
//

import SwiftUI

struct RestaurantCard: View {
    let restaurant: Restaurant
    var subtitle: Text?

    private var defaultSubtitle: Text {
        let cuisine = String(localized: restaurant.cuisine)
        guard let spokenPrice = restaurant.spokenPriceLevel else { return Text(verbatim: cuisine) }
        let price = String(repeating: "€", count: restaurant.priceLevel)
        return Text(verbatim: "\(cuisine) · \(price)")
            .accessibilityLabel(Text(verbatim: "\(cuisine), \(spokenPrice)"))
    }

    var body: some View {
        HStack(spacing: .space300) {
            RestaurantPhoto(restaurant: restaurant)
                .frame(width: 64, height: 64)
                .clipShape(.rect(cornerRadius: .radius300))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: .space100) {
                Text(verbatim: restaurant.name)
                    .font(.matchaTitleSmall)
                    .foregroundStyle(.v2Text)
                (subtitle ?? defaultSubtitle)
                    .font(.matchaLabel)
                    .foregroundStyle(.v2Text2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.space300)
        .background(.v2Surface, in: .rect(cornerRadius: .radius500))
        .overlay { RoundedRectangle(cornerRadius: .radius500).strokeBorder(.v2Line, lineWidth: 2) }
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
    #Preview("Light") {
        if let restaurant = SampleData.restaurants.first {
            VStack {
                RestaurantCard(restaurant: restaurant)
                RestaurantCard(restaurant: restaurant, subtitle: Text("Today · 20:30 · 2 people"))
            }
            .padding()
            .background(.v2Bg)
        }
    }

    #Preview("Dark") {
        if let restaurant = SampleData.restaurants.first {
            VStack {
                RestaurantCard(restaurant: restaurant)
                RestaurantCard(restaurant: restaurant, subtitle: Text("Today · 20:30 · 2 people"))
            }
            .padding()
            .background(.v2Bg)
            .preferredColorScheme(.dark)
        }
    }

    #Preview("AX3") {
        if let restaurant = SampleData.restaurants.first {
            RestaurantCard(restaurant: restaurant, subtitle: Text("Today · 20:30 · 2 people"))
                .padding()
                .background(.v2Bg)
                .dynamicTypeSize(.accessibility3)
        }
    }
#endif
