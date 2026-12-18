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

    /// Called with the suggested cuisine, to search for it.
    let onSearch: (String) -> Void

    var body: some View {
        if let cuisine = viewModel.suggestedCuisine {
            Button {
                onSearch(cuisine)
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
                        .accessibilityHidden(true)
                }
            }
            .buttonStyle(.plain)
        }
        if !viewModel.matchingPlaces.isEmpty {
            SectionHeader(
                title: LocalizedStringResource("Places", comment: "Explore search: title above matching places")
            )
            .padding(.top, .space200)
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
            .padding(.top, .space200)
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
                        ListPhoto(url: list.cover, size: .small)
                    }
                }
                .buttonStyle(.plain)
            }
        }
        if viewModel.isSearchFailed {
            SearchFailedView()
        } else if viewModel.findsNothing {
            ContentUnavailableView.search(text: viewModel.query)
        }
    }
}
