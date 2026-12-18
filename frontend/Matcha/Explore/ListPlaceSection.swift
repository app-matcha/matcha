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

    /// The photos open the restaurant page too, not only the name above them. VoiceOver gets only the name's link,
    /// which also reads the rank, tag and visited state the photos show.
    private var route: RestaurantRoute { RestaurantRoute(restaurantID: place.restaurantID) }

    var body: some View {
        VStack(alignment: .leading, spacing: .space400) {
            if place.layout == .lead {
                NavigationLink(value: route) {
                    ListLeadPhoto(place: place, rank: rank, isVisited: isVisited)
                }
                .buttonStyle(.plain)
                .accessibilityHidden(true)
                ListPlaceHeadline(place: place, rank: rank, isLead: true, isVisited: isVisited)
                    .padding(.horizontal, .screenMargin)
            } else {
                ListPlaceHeadline(place: place, rank: rank, isLead: false, isVisited: isVisited)
                    .padding(.horizontal, .screenMargin)
                NavigationLink(value: route) {
                    ListInsetPhotos(
                        photos: Array(place.photos.prefix(place.layout == .pair ? 2 : 1)),
                        isVisited: isVisited
                    )
                }
                .buttonStyle(.plain)
                .accessibilityHidden(true)
                .padding(.horizontal, .screenMargin)
            }
            VStack(alignment: .leading, spacing: .space400) {
                Text(verbatim: place.blurb)
                    .font(.matchaBody)
                    .foregroundStyle(.v2Text2)
                if let order = place.order {
                    OrderCallout(text: order)
                }
            }
            .padding(.horizontal, .screenMargin)
        }
        .padding(.bottom, .space1000)
    }
}

#if DEBUG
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
#endif
