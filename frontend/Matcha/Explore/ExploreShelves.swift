//
//  ExploreShelves.swift
//  Matcha
//

import SwiftUI

/// Explore's places once loaded: the hot and new shelves, then the lists.
struct ExploreShelves: View {
    let viewModel: ExploreViewModel
    let onSeeAll: (ShelfRoute) -> Void

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 28) {
            ForEach(ShelfRoute.allCases, id: \.self) { shelf in
                let places = viewModel.places(on: shelf)
                if !places.isEmpty {
                    PlaceShelf(title: shelf.title, places: places) { onSeeAll(shelf) }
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
            if viewModel.hot.isEmpty && viewModel.new.isEmpty && viewModel.lists.isEmpty {
                Text("Lists are coming soon", comment: "Explore: shown when there are no shelves or lists yet")
                    .font(.matchaBodyStrong)
                    .foregroundStyle(.v2Text2)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 16)
            }
        }
    }
}

#Preview("Light") {
    @Previewable @State var viewModel = ExploreViewModel()
    NavigationStack {
        ScrollView {
            ExploreShelves(viewModel: viewModel) { _ in }
        }
        .background(.v2Bg)
    }
    .task { await viewModel.load() }
}

#Preview("Dark") {
    @Previewable @State var viewModel = ExploreViewModel()
    NavigationStack {
        ScrollView {
            ExploreShelves(viewModel: viewModel) { _ in }
        }
        .background(.v2Bg)
    }
    .task { await viewModel.load() }
    .preferredColorScheme(.dark)
}
