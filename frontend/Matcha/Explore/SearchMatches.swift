//
//  SearchMatches.swift
//  Matcha
//

import SwiftUI

/// What Explore suggests for the text in the search field: a cuisine to see every place of, then the places and
/// lists that match.
struct SearchMatches: View {
    let viewModel: ExploreViewModel
    let onOpenPlace: (ListPlace) -> Void
    let onOpenList: (PlaceList) -> Void
    /// Called after a search runs from the suggested cuisine.
    let onSearch: () -> Void

    var body: some View {
        if let cuisine = viewModel.suggestedCuisine {
            Button {
                Task {
                    if await viewModel.search(for: cuisine) { onSearch() }
                }
            } label: {
                SearchResultRow(
                    title: Text(verbatim: cuisine),
                    subtitle: Text(
                        "Every \(cuisine.lowercased()) place",
                        comment: "Explore search: under a suggested cuisine; the value is the cuisine, e.g. seafood"
                    )
                ) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.v2Text)
                }
            }
            .buttonStyle(.plain)
        }
        if !viewModel.matchingPlaces.isEmpty {
            SectionHeader(
                title: LocalizedStringResource("Places", comment: "Explore search: title above matching places")
            )
            .padding(.top, 8)
            ForEach(viewModel.matchingPlaces) { place in
                Button {
                    viewModel.remember(place.name)
                    onOpenPlace(place)
                } label: {
                    PlaceResultRow(place: place)
                }
                .buttonStyle(.plain)
            }
        }
        if !viewModel.matchingLists.isEmpty {
            SectionHeader(
                title: LocalizedStringResource("Lists", comment: "Explore search: title above matching lists")
            )
            .padding(.top, 8)
            ForEach(viewModel.matchingLists) { list in
                Button {
                    onOpenList(list)
                } label: {
                    SearchResultRow(
                        title: Text(verbatim: list.title),
                        subtitle: Text(
                            "List · \(list.places.count) places",
                            comment: "Explore search: under a matching list; the value is its number of places"
                        )
                    ) {
                        ListPhoto(url: list.cover, showsIcon: false, size: .small)
                    }
                }
                .buttonStyle(.plain)
            }
        }
        if viewModel.searchFailed {
            Text(
                "Couldn’t search. Check your connection and try again.",
                comment: "Explore search: message under the field when a search can't reach the server"
            )
            .font(.matchaBodyStrong)
            .foregroundStyle(.v2Text2)
            .frame(maxWidth: .infinity)
            .padding(.top, 16)
        } else if viewModel.findsNothing {
            ContentUnavailableView.search(text: viewModel.query)
        }
    }
}

#Preview("Light") {
    @Previewable @State var viewModel = ExploreViewModel()
    ScrollView {
        LazyVStack(alignment: .leading, spacing: 16) {
            SearchMatches(viewModel: viewModel, onOpenPlace: { _ in }, onOpenList: { _ in }, onSearch: {})
        }
        .padding(.horizontal, .screenMargin)
    }
    .background(.v2Bg)
    .task {
        await viewModel.load()
        viewModel.query = "sea"
        await viewModel.findMatches()
    }
}

#Preview("Dark") {
    @Previewable @State var viewModel = ExploreViewModel()
    ScrollView {
        LazyVStack(alignment: .leading, spacing: 16) {
            SearchMatches(viewModel: viewModel, onOpenPlace: { _ in }, onOpenList: { _ in }, onSearch: {})
        }
        .padding(.horizontal, .screenMargin)
    }
    .background(.v2Bg)
    .task {
        await viewModel.load()
        viewModel.query = "sea"
        await viewModel.findMatches()
    }
    .preferredColorScheme(.dark)
}
