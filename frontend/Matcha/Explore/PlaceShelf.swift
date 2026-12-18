//
//  PlaceShelf.swift
//  Matcha
//

import SwiftUI

/// A titled row of places that scrolls sideways, such as "Hot right now".
struct PlaceShelf: View {
    let title: LocalizedStringResource
    let places: [ListPlace]
    let onSeeAll: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: .space300) {
            SectionHeader(
                title: title,
                trailing: Text("See all", comment: "Explore: shelf button that shows the shelf's places on the map"),
                action: onSeeAll
            )
            .padding(.horizontal, .screenMargin)
            ScrollView(.horizontal) {
                LazyHStack(alignment: .top, spacing: .space300) {
                    ForEach(places) { place in
                        NavigationLink(value: RestaurantRoute(restaurantID: place.restaurantID)) {
                            PlaceSquareCard(place: place)
                        }
                        .buttonStyle(.plain)
                        .containerRelativeFrame(.horizontal, count: 9, span: 4, spacing: .space300)
                    }
                }
                .scrollTargetLayout()
            }
            .contentMargins(.horizontal, .screenMargin, for: .scrollContent)
            .scrollTargetBehavior(.viewAligned)
            .scrollIndicators(.hidden)
        }
    }
}
