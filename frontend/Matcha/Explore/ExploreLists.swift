//
//  ExploreLists.swift
//  Matcha
//

import SwiftUI

/// The sheet's content when no search is shown: the hot and new shelves, then the lists.
struct ExploreLists: View {
    let viewModel: ExploreViewModel
    /// Called with a shelf's title and places after its See all.
    let onShowOnMap: (String, [ListPlace]) -> Void

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 28) {
            if !viewModel.hot.isEmpty {
                let title = LocalizedStringResource("Hot right now", comment: "Explore: title of the hot places shelf")
                PlaceShelf(title: title, places: viewModel.hot) {
                    onShowOnMap(String(localized: title), viewModel.hot)
                }
            }
            if !viewModel.new.isEmpty {
                let title = LocalizedStringResource("New in Lisbon", comment: "Explore: title of the new places shelf")
                PlaceShelf(title: title, places: viewModel.new) {
                    onShowOnMap(String(localized: title), viewModel.new)
                }
            }
            if let featured = viewModel.featuredList {
                NavigationLink(value: ListRoute(listID: featured.id)) {
                    FeaturedListCard(progress: viewModel.progress(of: featured))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, .screenMargin)
            }
            if !viewModel.otherLists.isEmpty {
                ListShelf(lists: viewModel.otherLists)
            }
        }
    }
}

#Preview("Light") {
    NavigationStack {
        ScrollView {
            ExploreLists(viewModel: ExploreViewModel()) { _, _ in }
        }
        .background(.v2Bg)
    }
}

#Preview("AX3") {
    NavigationStack {
        ScrollView {
            ExploreLists(viewModel: ExploreViewModel()) { _, _ in }
        }
        .background(.v2Bg)
    }
    .dynamicTypeSize(.accessibility3)
}
