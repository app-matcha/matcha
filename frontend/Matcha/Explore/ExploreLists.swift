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
    var onRetry: () async -> Void = {}

    var body: some View {
        switch viewModel.phase {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity)
                .padding(.top, 24)
        case .failed:
            ContentUnavailableView {
                Label {
                    Text("Couldn’t load Explore", comment: "Explore: message when the places fail to load")
                } icon: {
                    Image(systemName: "exclamationmark.triangle")
                }
            } actions: {
                Button {
                    Task { await onRetry() }
                } label: {
                    Text("Try again", comment: "Explore: button that loads the places again")
                }
                .buttonStyle(.matchaPrimary)
                .containerRelativeFrame(.horizontal) { width, _ in width - 2 * .screenMargin }
            }
        case .loaded:
            shelves
        }
    }

    private var shelves: some View {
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
            if viewModel.hot.isEmpty && viewModel.new.isEmpty && viewModel.lists.isEmpty {
                ContentUnavailableView {
                    Label {
                        Text("Lists are coming soon", comment: "Explore: shown when there are no shelves or lists yet")
                    } icon: {
                        Image(systemName: "list.bullet")
                    }
                }
            }
        }
    }
}

#Preview("Light") {
    @Previewable @State var viewModel = ExploreViewModel()
    NavigationStack {
        ScrollView {
            ExploreLists(viewModel: viewModel) { _, _ in }
        }
        .background(.v2Bg)
    }
    .task { await viewModel.load() }
}

#Preview("AX3") {
    @Previewable @State var viewModel = ExploreViewModel()
    NavigationStack {
        ScrollView {
            ExploreLists(viewModel: viewModel) { _, _ in }
        }
        .background(.v2Bg)
    }
    .task { await viewModel.load() }
    .dynamicTypeSize(.accessibility3)
}
