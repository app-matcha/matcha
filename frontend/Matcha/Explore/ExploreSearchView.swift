//
//  ExploreSearchView.swift
//  Matcha
//

import SwiftUI

/// Search over Explore's places and lists: recent searches until the user types, then matches as they type.
struct ExploreSearchView: View {
    @Bindable var viewModel: ExploreViewModel
    let onOpenPlace: (ListPlace) -> Void
    let onOpenList: (PlaceList) -> Void
    /// Called after a search runs or the user cancels.
    let onClose: () -> Void

    @FocusState private var isFocused: Bool
    @ScaledMetric(relativeTo: .body) private var fieldHeight = 48.0

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                field
                Button(role: .close, action: cancel) {
                    Label {
                        Text("Cancel", comment: "Explore search: button that closes search")
                    } icon: {
                        Image(systemName: "xmark")
                    }
                    .labelStyle(.iconOnly)
                }
                .buttonStyle(.glass)
                .buttonBorderShape(.circle)
                .controlSize(.large)
                .tint(.v2Text)
            }
            .padding(.horizontal, .screenMargin)
            .padding(.vertical, 8)

            List {
                if isQueryEmpty {
                    recent
                } else {
                    matches
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .overlay {
                if hasNoMatches {
                    ContentUnavailableView.search(text: viewModel.query)
                }
            }
        }
        .background(.v2Bg)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, cancel)
        .onAppear { isFocused = true }
        .task(id: viewModel.query) {
            do {
                try await Task.sleep(for: .milliseconds(300))
            } catch {
                return
            }
            await viewModel.search()
        }
    }

    private var trimmedQuery: String {
        viewModel.query.trimmingCharacters(in: .whitespaces)
    }

    private var isQueryEmpty: Bool {
        trimmedQuery.isEmpty
    }

    private var hasNoMatches: Bool {
        trimmedQuery.count >= 2 && viewModel.suggestedCuisine == nil
            && viewModel.matchingPlaces.isEmpty && viewModel.matchingLists.isEmpty
    }

    private func cancel() {
        viewModel.query = ""
        onClose()
    }

    private var field: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.v2Text2)
                .accessibilityHidden(true)
            TextField(
                text: $viewModel.query,
                prompt: Text("Search restaurants", comment: "Explore: placeholder of the search field")
            ) {
                Text("Search restaurants", comment: "Explore: placeholder of the search field")
            }
            .font(.matchaBody)
            .foregroundStyle(.v2Text)
            .focused($isFocused)
            .submitLabel(.search)
            .autocorrectionDisabled()
            .accessibilityAddTraits(.isSearchField)
            .onSubmit {
                Task {
                    await viewModel.submit()
                    onClose()
                }
            }
            if !viewModel.query.isEmpty {
                Button {
                    viewModel.query = ""
                } label: {
                    Label {
                        Text("Clear", comment: "Explore search: button that clears the typed search")
                    } icon: {
                        Image(systemName: "xmark.circle.fill")
                    }
                    .labelStyle(.iconOnly)
                    .foregroundStyle(.v2Text3)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(.rect)
                }
            }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: fieldHeight)
        .background(.v2Surface, in: .rect(cornerRadius: 14))
        .overlay { RoundedRectangle(cornerRadius: 14).strokeBorder(.v2Line, lineWidth: 2) }
    }

    @ViewBuilder private var recent: some View {
        if !viewModel.recentSearches.isEmpty {
            Section {
                ForEach(viewModel.recentSearches, id: \.self) { text in
                    Button {
                        Task {
                            await viewModel.runRecent(text)
                            onClose()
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
                    .listRowBackground(Color.clear)
                }
            } header: {
                Text("Recent", comment: "Explore search: title above the user's recent searches")
            }
        }
    }

    @ViewBuilder private var matches: some View {
        if let cuisine = viewModel.suggestedCuisine {
            Button {
                Task {
                    await viewModel.showCuisine(cuisine)
                    onClose()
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
            .listRowBackground(Color.clear)
        }
        if !viewModel.matchingPlaces.isEmpty {
            Section {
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
                    .listRowBackground(Color.clear)
                }
            } header: {
                Text("Places", comment: "Explore search: title above matching places")
            }
        }
        if !viewModel.matchingLists.isEmpty {
            Section {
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
                    .listRowBackground(Color.clear)
                }
            } header: {
                Text("Lists", comment: "Explore search: title above matching lists")
            }
        }
    }
}

#Preview("Light") {
    @Previewable @State var viewModel = ExploreViewModel()
    ExploreSearchView(viewModel: viewModel, onOpenPlace: { _ in }, onOpenList: { _ in }, onClose: {})
        .task { await viewModel.load() }
}

#Preview("Dark") {
    @Previewable @State var viewModel = ExploreViewModel()
    ExploreSearchView(viewModel: viewModel, onOpenPlace: { _ in }, onOpenList: { _ in }, onClose: {})
        .task { await viewModel.load() }
        .preferredColorScheme(.dark)
}
