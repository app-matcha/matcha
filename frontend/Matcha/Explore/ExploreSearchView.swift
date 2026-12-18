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
            HStack(spacing: .space300) {
                field
                Button(action: cancel) {
                    Text("Cancel", comment: "Explore search: button that closes search")
                        .font(.matchaBodyStrong)
                        .foregroundStyle(.v2PrimaryText)
                        .frame(minWidth: .minimumTapTarget, minHeight: .minimumTapTarget)
                        .contentShape(.rect)
                }
            }
            .padding(.horizontal, .screenMargin)
            .padding(.vertical, .space200)

            ScrollView {
                LazyVStack(alignment: .leading, spacing: .space400) {
                    if viewModel.query.trimmingCharacters(in: .whitespaces).isEmpty {
                        recent
                    } else {
                        matches
                    }
                }
                .padding(.horizontal, .screenMargin)
                .padding(.vertical, .space200)
            }
            .scrollDismissesKeyboard(.interactively)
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

    private var field: some View {
        HStack(spacing: .space200) {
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
                    .frame(minWidth: .minimumTapTarget, minHeight: .minimumTapTarget)
                    .contentShape(.rect)
                }
            }
        }
        .padding(.horizontal, .space300)
        .frame(minHeight: fieldHeight)
        .background(.v2Surface, in: .rect(cornerRadius: .radius300))
        .overlay { RoundedRectangle(cornerRadius: .radius300).strokeBorder(.v2Line, lineWidth: 2) }
    }

    @ViewBuilder private var recent: some View {
        if !viewModel.recentSearches.isEmpty {
            sectionTitle(Text("Recent", comment: "Explore search: title above the user's recent searches"))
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

    private func cancel() {
        viewModel.query = ""
        onClose()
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
        ExploreSearchView(
            viewModel: viewModel, onOpenPlace: NoAction.run, onOpenList: NoAction.run,
            onClose: NoAction.run
        )
        .sampleEnvironment()
        .task { await viewModel.load() }
    }

    #Preview("Dark") {
        @Previewable @State var viewModel = ExploreViewModel(service: SampleListsService())
        ExploreSearchView(
            viewModel: viewModel, onOpenPlace: NoAction.run, onOpenList: NoAction.run,
            onClose: NoAction.run
        )
        .sampleEnvironment()
        .task { await viewModel.load() }
        .preferredColorScheme(.dark)
    }
#endif
