//
//  ExploreSearchSuggestions.swift
//  Matcha
//

import SwiftUI

/// What shows in Explore's sheet while the search field is being typed in: recent searches until the user types,
/// then matches as they type.
struct ExploreSearchSuggestions: View {
    @Bindable var viewModel: ExploreViewModel
    let onOpenPlace: (ListPlace) -> Void
    let onOpenList: (PlaceList) -> Void
    /// Called after a search runs from a suggestion.
    let onSearch: () -> Void

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 16) {
            if viewModel.hasQuery {
                matches
            } else {
                recent
            }
        }
        .padding(.horizontal, .screenMargin)
        .task(id: viewModel.query) {
            do {
                try await Task.sleep(for: .milliseconds(300))
            } catch {
                return
            }
            await viewModel.search()
        }
    }

    @ViewBuilder private var recent: some View {
        if !viewModel.recentSearches.isEmpty {
            sectionTitle(Text("Recent", comment: "Explore search: title above the user's recent searches"))
            ForEach(viewModel.recentSearches, id: \.self) { text in
                Button {
                    Task {
                        if await viewModel.runRecent(text) { onSearch() }
                    }
                } label: {
                    SearchResultRow(
                        title: Text(verbatim: text),
                        subtitle: Text("Recent search", comment: "Explore search: label under a recent search")
                    ) {
                        Image(systemName: "clock.fill")
                            .foregroundStyle(.v2Text)
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    @ViewBuilder private var matches: some View {
        if let cuisine = viewModel.suggestedCuisine {
            Button {
                Task {
                    if await viewModel.showCuisine(cuisine) { onSearch() }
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
            sectionTitle(Text("Places", comment: "Explore search: title above matching places"))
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
            sectionTitle(Text("Lists", comment: "Explore search: title above matching lists"))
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
        if viewModel.findsNothing {
            ContentUnavailableView.search(text: viewModel.query)
        }
    }

    private func sectionTitle(_ text: Text) -> some View {
        text
            .font(.matchaSection)
            .foregroundStyle(.v2Text)
            .accessibilityAddTraits(.isHeader)
            .padding(.top, 8)
    }
}

#Preview("Light") {
    @Previewable @State var viewModel = ExploreViewModel()
    ScrollView {
        ExploreSearchSuggestions(viewModel: viewModel, onOpenPlace: { _ in }, onOpenList: { _ in }, onSearch: {})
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
        ExploreSearchSuggestions(viewModel: viewModel, onOpenPlace: { _ in }, onOpenList: { _ in }, onSearch: {})
    }
    .background(.v2Bg)
    .task {
        await viewModel.load()
        viewModel.query = "sea"
    }
    .preferredColorScheme(.dark)
}
