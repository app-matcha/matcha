//
//  PlaceResultList.swift
//  Matcha
//

import SwiftUI

/// Places listed one per row, each opening its restaurant.
struct PlaceResultList: View {
    let places: [ListPlace]

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 16) {
            ForEach(places) { place in
                NavigationLink(value: RestaurantRoute(restaurantID: place.restaurantID)) {
                    PlaceResultRow(place: place)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, .screenMargin)
    }
}

#Preview("Light") {
    NavigationStack {
        ScrollView {
            PlaceResultList(places: SampleData.lists[1].places)
        }
        .background(.v2Bg)
    }
}

#Preview("Dark") {
    NavigationStack {
        ScrollView {
            PlaceResultList(places: SampleData.lists[1].places)
        }
        .background(.v2Bg)
    }
    .preferredColorScheme(.dark)
}
