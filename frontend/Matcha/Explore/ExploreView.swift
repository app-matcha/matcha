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
                ExploreMap(pins: viewModel.pins, position: $position, scope: mapScope) { place in
                    path.append(RestaurantRoute(restaurantID: place.restaurantID))
                }
                .equatable()
                // Keeps the Apple Maps logo, Legal link and automatic framing above the sheet.
                .safeAreaPadding(.bottom, mapBottomInset)
                // NOTE: automatic framing fits the pins' points, not their photos, so without this margin the pins
                // nearest an edge show only half, cut off by the sheet or the status bar.
                .safeAreaPadding(min(pinMargin, PlacePin.maxSize / 2 + 6))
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
                    if showsSuggestions {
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
                // VoiceOver's escape gesture; lowering the sheet also leaves search.
                .accessibilityAction(.escape) { withAnimation(animation) { isExpanded = false } }
                // Read before the map's pins.
                .accessibilitySortPriority(1)
                // Laid out from the top of the screen, so the expanded sheet covers the status bar itself.
                .ignoresSafeArea(edges: .top)
            }
            // NOTE: the whole screen ignores the keyboard, not only the sheet, which would otherwise outgrow the
            // shrunk screen and sit partly above its top; the sheet's content makes room for the keyboard instead.
            .ignoresSafeArea(.keyboard)
            .mapScope(mapScope)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .onChange(of: isSearching) { _, searching in
                if searching { withAnimation(animation) { isExpanded = true } }
            }
            // Lowering the sheet over suggestions closes search, as the close button does, rather than leaving
            // the keyboard or a half-typed search over the lists.
            .onChange(of: isExpanded) { _, expanded in
                if !expanded && (isSearching || viewModel.hasUnrunQuery) { cancelSearch() }
            }
            .onChange(of: viewModel.pins.map(\.id)) { _, ids in
                // A search that found nothing leaves the map where it was.
                if !ids.isEmpty { withAnimation(animation) { position = .automatic } }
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

    /// Suggestions stay up after the keyboard goes while what is typed hasn't been searched for, such as on the
    /// way back from a place opened from them.
    private var showsSuggestions: Bool {
        isSearching || (isExpanded && viewModel.hasUnrunQuery)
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
        // A page opened while the search was running stays in front.
        guard path.isEmpty else { return }
        isSearching = false
        withAnimation(animation) { isExpanded = false }
    }

    /// Lowers the keyboard before a page is pushed, so the push doesn't have to take it away mid-transition.
    private func open(_ route: some Hashable) {
        isSearching = false
        path.append(route)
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
