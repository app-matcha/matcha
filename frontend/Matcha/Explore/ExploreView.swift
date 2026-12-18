//
//  ExploreView.swift
//  Matcha
//

import MapKit
import SwiftUI

struct ExploreView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var viewModel = ExploreViewModel()
    @State private var path = NavigationPath()
    @State private var isExpanded = false
    @State private var isSearching = false
    @State private var mapBottomInset = 0.0
    @State private var keyboardTop = Double.infinity
    @State private var topInset = 0.0
    /// Half a map pin, with room for its ring and shadow.
    @ScaledMetric(relativeTo: .body) private var pinMargin = 28.0
    @State private var position = MapCameraPosition.region(ExploreMap.lisbon)
    @Namespace private var mapScope

    var body: some View {
        NavigationStack(path: $path) {
            ZStack(alignment: .top) {
                ExploreMap(pins: pins, position: $position, scope: mapScope) { place in
                    path.append(RestaurantRoute(restaurantID: place.restaurantID))
                }
                // Keeps the Apple Maps logo, Legal link and automatic framing above the sheet.
                .safeAreaPadding(.bottom, mapBottomInset)
                // NOTE: automatic framing fits the pins' points, not their photos, so without this margin the pins
                // nearest an edge show only half, cut off by the sheet or the status bar.
                .safeAreaPadding(pinMargin)
                .ignoresSafeArea()
                .accessibilityHidden(isExpanded)
                // Hidden under the expanded sheet, the map takes no touches, so no flick on the list can pan it.
                .allowsHitTesting(!isExpanded)

                ExploreSheet(
                    isExpanded: $isExpanded,
                    mapBottomInset: $mapBottomInset,
                    keyboardTop: isSearching ? keyboardTop : .infinity,
                    topInset: topInset
                ) {
                    SystemSearchBar(
                        text: $viewModel.query,
                        isFocused: $isSearching,
                        keyboardTop: $keyboardTop,
                        prompt: String(
                            localized: "Search restaurants",
                            comment: "Explore: placeholder of the search field"
                        ),
                        onSubmit: submit,
                        onCancel: cancelSearch
                    )
                    // NOTE: the system bar insets its field by 8 points on each side; this lines the field up with
                    // the sheet's content.
                    .padding(.horizontal, -8)
                } content: {
                    if isSearching {
                        ExploreSearchSuggestions(viewModel: viewModel) { place in
                            open(RestaurantRoute(restaurantID: place.restaurantID))
                        } onOpenList: { list in
                            open(ListRoute(listID: list.id))
                        } onSearch: {
                            showResults()
                        }
                    } else if let result = viewModel.searchResult {
                        ExploreSearchResults(result: result)
                    } else {
                        ExploreLists(
                            viewModel: viewModel,
                            onSeeAll: { path.append($0) },
                            onRetry: load
                        )
                    }
                } accessory: {
                    MapUserLocationButton(scope: mapScope)
                        .buttonBorderShape(.circle)
                        .tint(.v2Text)
                }
                .accessibilityAction(.escape, lower)
                // Laid out from the top of the screen, so the expanded sheet covers the status bar itself.
                .ignoresSafeArea(edges: .top)
            }
            // NOTE: the whole screen keeps its size when the keyboard opens, and the sheet's content gets room for
            // the keyboard instead. Were only the sheet to ignore the keyboard, the screen around it would shrink
            // and the sheet, now the taller of the two, would be placed partly above the top of the screen.
            .ignoresSafeArea(.keyboard)
            .mapScope(mapScope)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .onChange(of: isSearching) { _, searching in
                if searching { withAnimation(animation) { isExpanded = true } }
            }
            // Pulling the sheet down from the top while typing closes search, as the close button does, rather
            // than leaving the keyboard over everything under the field.
            .onChange(of: isExpanded) { _, expanded in
                if !expanded && isSearching { cancelSearch() }
            }
            // Clearing the field of a search that ran takes its pins off the map too.
            .onChange(of: viewModel.query) { _, query in
                if query.isEmpty && viewModel.searchResult != nil {
                    withAnimation(animation) { viewModel.clearSearch() }
                }
            }
            .onChange(of: pins.map(\.id)) {
                withAnimation(animation) { position = .automatic }
            }
            // NOTE: the task runs again each time a pushed page pops; reloading then would move the map and the lists
            // under the user.
            .task { if viewModel.phase != .loaded { await load() } }
            .navigationDestination(for: RestaurantRoute.self) { RestaurantDetailView(route: $0) }
            .navigationDestination(for: ShelfRoute.self) { ShelfPageView(route: $0, places: viewModel.places(on: $0)) }
            .navigationDestination(for: ListRoute.self) { route in
                if let list = viewModel.list(id: route.listID) {
                    ListPageView(
                        progress: viewModel.progress(of: list),
                        keepReading: Array(viewModel.lists.filter { $0.id != list.id }.prefix(2))
                    )
                }
            }
        }
        // NOTE: read outside the screen's own layout, where the status bar's height doesn't change with the keyboard.
        .onGeometryChange(for: Double.self) { $0.safeAreaInsets.top } action: { topInset = $0 }
    }

    private var pins: [ListPlace] {
        viewModel.pins()
    }

    private var animation: Animation? {
        reduceMotion ? nil : .snappy
    }

    private func load() async {
        await viewModel.load(near: await LocationService.shared.current())
    }

    private func submit() {
        Task {
            if await viewModel.submit() { showResults() }
        }
    }

    /// Lowers the sheet onto the search that just ran, so its pins show.
    private func showResults() {
        isSearching = false
        withAnimation(animation) { isExpanded = false }
    }

    /// Lowers the keyboard before a page is pushed, so the push doesn't have to take it away mid-transition.
    private func open(_ route: some Hashable) {
        isSearching = false
        path.append(route)
    }

    /// VoiceOver's escape gesture: out of search first, then down from over the map.
    private func lower() {
        if isSearching {
            cancelSearch()
        } else if isExpanded {
            withAnimation(animation) { isExpanded = false }
        }
    }

    private func cancelSearch() {
        isSearching = false
        withAnimation(animation) {
            viewModel.clearSearch()
            isExpanded = false
        }
    }
}

#Preview("Light") {
    ExploreView()
        .environment(SavedStore())
        .environment(AccountStore())
}

#Preview("Dark") {
    ExploreView()
        .environment(SavedStore())
        .environment(AccountStore())
        .preferredColorScheme(.dark)
}
