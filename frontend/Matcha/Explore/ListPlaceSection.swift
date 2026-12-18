//
//  ListPlaceSection.swift
//  Matcha
//

import SwiftUI

/// One place on a list page. A lead place opens on a full-width photo; the others put the name first.
struct ListPlaceSection: View {
    let place: ListPlace
    /// The big number on a ranked list; nil on a tagged one.
    let rank: Int?
    let isVisited: Bool

    /// The photos open the restaurant page too, not only the name above them.
    private var route: RestaurantRoute { RestaurantRoute(restaurantID: place.restaurantID) }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if place.layout == .lead {
                NavigationLink(value: route) {
                    ListLeadPhoto(place: place, rank: rank, isVisited: isVisited)
                }
                .buttonStyle(.plain)
                ListPlaceHeadline(place: place, rank: nil, showsTag: false)
                    .padding(.horizontal, .screenMargin)
            } else {
                ListPlaceHeadline(place: place, rank: rank, showsTag: true)
                    .padding(.horizontal, .screenMargin)
                NavigationLink(value: route) {
                    ListInsetPhotos(
                        photos: Array(place.photos.prefix(place.layout == .pair ? 2 : 1)),
                        isVisited: isVisited
                    )
                }
                .buttonStyle(.plain)
                .padding(.horizontal, .screenMargin)
            }
            VStack(alignment: .leading, spacing: 16) {
                Text(verbatim: place.blurb)
                    .font(.matchaBody)
                    .foregroundStyle(.v2Text2)
                if let order = place.order {
                    OrderCallout(text: order)
                }
            }
            .padding(.horizontal, .screenMargin)
        }
        .padding(.bottom, 40)
    }
}

#Preview("Ranked") {
    ScrollView {
        ForEach(SampleData.lists[0].places.prefix(3).enumerated(), id: \.element.id) { index, place in
            ListPlaceSection(place: place, rank: index + 1, isVisited: index == 1)
        }
    }
    .background(.v2Bg)
}

#Preview("Tagged, dark") {
    ScrollView {
        ForEach(SampleData.lists[2].places.prefix(3)) { place in
            ListPlaceSection(place: place, rank: nil, isVisited: false)
        }
    }
    .background(.v2Bg)
    .preferredColorScheme(.dark)
}
