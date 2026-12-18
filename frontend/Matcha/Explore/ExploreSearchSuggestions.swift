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
        LazyVStack(alignment: .leading, spacing: .space400) {
            if viewModel.query.trimmingCharacters(in: .whitespaces).isEmpty {
                recent
            } else {
                matches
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
                        await viewModel.runRecent(text)
                        onSearch()
                    }
                } label: {
                    SearchResultRow(
                        title: Text(verbatim: text),
                        subtitle: Text("Recent search", comment: "Explore search: label under a recent search")
                    ) {
                        Image(systemName: "clock.fill")
                            .foregroundStyle(.v2Text)
                            .accessibilityHidden(true)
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
                    await viewModel.showCuisine(cuisine)
                    onSearch()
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
                        .accessibilityHidden(true)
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
                    SearchResultRow(
                        title: Text(verbatim: place.name),
                        subtitle: Text(verbatim: place.metaLine)
                            .accessibilityLabel(Text(verbatim: place.spokenMetaLine))
                    ) {
                        ListPhoto(url: place.photos.first, showsIcon: false)
                    }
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
                        ListPhoto(url: list.cover, showsIcon: false)
                    }
                }
                .buttonStyle(.plain)
            }
        }
        if viewModel.isSearchFailed {
            SearchFailedView()
        } else if viewModel.query.trimmingCharacters(in: .whitespaces).count >= 2, viewModel.suggestedCuisine == nil,
            viewModel.matchingPlaces.isEmpty, viewModel.matchingLists.isEmpty
        {
            ContentUnavailableView.search(text: viewModel.query)
        }
    }

    private func sectionTitle(_ text: Text) -> some View {
        text
            .font(.matchaSection)
            .foregroundStyle(.v2Text)
            .accessibilityAddTraits(.isHeader)
            .padding(.top, .space200)
    }
}

#if DEBUG
    #Preview("Light") {
        @Previewable @State var viewModel = ExploreViewModel(service: SampleListsService())
        ScrollView {
            ExploreSearchSuggestions(
                viewModel: viewModel, onOpenPlace: NoAction.run, onOpenList: NoAction.run, onSearch: NoAction.run
            )
        }
        .background(.v2Bg)
        .sampleEnvironment()
        .task {
            await viewModel.load()
            viewModel.remember("Ramen")
        }
    }

    #Preview("Dark") {
        @Previewable @State var viewModel = ExploreViewModel(service: SampleListsService())
        ScrollView {
            ExploreSearchSuggestions(
                viewModel: viewModel, onOpenPlace: NoAction.run, onOpenList: NoAction.run, onSearch: NoAction.run
            )
        }
        .background(.v2Bg)
        .sampleEnvironment()
        .task {
            await viewModel.load()
            viewModel.query = "sea"
        }
        .preferredColorScheme(.dark)
    }
#endif
