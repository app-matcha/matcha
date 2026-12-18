//
//  ShelfPageView.swift
//  Matcha
//

import SwiftUI

/// Every place on one of Explore's shelves, opened with See all.
struct ShelfPageView: View {
    let route: ShelfRoute
    let places: [ListPlace]

    var body: some View {
        ScrollView {
            PlaceResultList(places: places)
        }
        .background(.v2Bg)
        .navigationTitle(Text(route.title))
    }
}

#Preview("Light") {
    NavigationStack {
        ShelfPageView(route: .hot, places: SampleData.lists[1].places)
    }
}

#Preview("Dark") {
    NavigationStack {
        ShelfPageView(route: .new, places: SampleData.lists[1].places)
    }
    .preferredColorScheme(.dark)
}
