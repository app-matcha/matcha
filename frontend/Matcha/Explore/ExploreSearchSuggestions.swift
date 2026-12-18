//
//  ExploreSearchSuggestions.swift
//  Matcha
//

import SwiftUI

/// What shows in Explore's sheet while the search field is being typed in: recent searches until the user types,
/// then matches as they type.
struct ExploreSearchSuggestions: View {
    let viewModel: ExploreViewModel
    let onOpenPlace: (ListPlace) -> Void
    let onOpenList: (PlaceList) -> Void
    /// Called with the search a suggestion stands for.
    let onSearch: (String) -> Void

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 16) {
            if viewModel.hasQuery {
                SearchMatches(
                    viewModel: viewModel,
                    onOpenPlace: onOpenPlace,
                    onOpenList: onOpenList,
                    onSearch: onSearch
                )
            } else {
                RecentSearches(viewModel: viewModel, onSearch: onSearch)
            }
        }
        .padding(.horizontal, .screenMargin)
        .task(id: viewModel.query) {
            guard (try? await Task.sleep(for: .milliseconds(300))) != nil else { return }
            await viewModel.findMatches()
        }
    }
}

#Preview("Light") {
    @Previewable @State var viewModel = ExploreViewModel()
    ScrollView {
        ExploreSearchSuggestions(viewModel: viewModel, onOpenPlace: { _ in }, onOpenList: { _ in }, onSearch: { _ in })
    }
    .background(.v2Bg)
    .task {
        await viewModel.load()
        viewModel.remember("Ramen")
    }
}

#Preview("Dark") {
    @Previewable @State var viewModel = ExploreViewModel()
    ScrollView {
        ExploreSearchSuggestions(viewModel: viewModel, onOpenPlace: { _ in }, onOpenList: { _ in }, onSearch: { _ in })
    }
    .background(.v2Bg)
    .task {
        await viewModel.load()
        viewModel.query = "sea"
    }
    .preferredColorScheme(.dark)
}
