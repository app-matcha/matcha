//
//  ExploreLists.swift
//  Matcha
//

import SwiftUI

/// The sheet's content when no search is shown: the hot and new shelves, then the lists.
struct ExploreLists: View {
    let viewModel: ExploreViewModel
    let onShowOnMap: (ExploreFilter) -> Void

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 28) {
            if !viewModel.hot.isEmpty {
                PlaceShelf(
                    title: LocalizedStringResource("Hot right now", comment: "Explore: title of the hot places shelf"),
                    places: viewModel.hot
                ) { onShowOnMap(.hot) }
            }
            if !viewModel.new.isEmpty {
                PlaceShelf(
                    title: LocalizedStringResource("New in Lisbon", comment: "Explore: title of the new places shelf"),
                    places: viewModel.new
                ) { onShowOnMap(.new) }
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
            ExploreLists(viewModel: ExploreViewModel()) { _ in }
        }
        .background(.v2Bg)
    }
}

#Preview("AX3") {
    NavigationStack {
        ScrollView {
            ExploreLists(viewModel: ExploreViewModel()) { _ in }
        }
        .background(.v2Bg)
    }
    .dynamicTypeSize(.accessibility3)
}
