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

#if DEBUG
    #Preview("Light") {
        NavigationStack {
            ShelfPageView(route: .hot, places: SampleData.lists[1].places)
        }
        .sampleEnvironment()
    }

    #Preview("Dark") {
        NavigationStack {
            ShelfPageView(route: .new, places: SampleData.lists[1].places)
        }
        .sampleEnvironment()
        .preferredColorScheme(.dark)
    }
#endif
