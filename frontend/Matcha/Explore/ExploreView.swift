//
//  ExploreView.swift
//  Matcha
//

import MapKit
import SwiftUI

struct ExploreView: View {
    let services: AppServices

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var viewModel: ExploreViewModel
    @State private var path = NavigationPath()
    @State private var isExpanded = false
    @State private var isSearching = false
    @State private var mapBottomInset = 0.0
    @State private var keyboardTop = Double.infinity
    @State private var topInset = 0.0
    @State private var position = MapCameraPosition.region(ExploreMap.lisbon)
    @Namespace private var mapScope

    /// How far a map pin reaches from its point: half its photo, then its ring's shadow.
    @ScaledMetric(relativeTo: .body) private var pinReach = 28.0

    init(services: AppServices) {
        self.services = services
        _viewModel = State(initialValue: ExploreViewModel(service: services.lists))
    }

    var body: some View {
        NavigationStack(path: $path) {
            sheet
                // NOTE: behind the sheet, not beside it. The map's padding gives it a least height, which as a
                // sibling would size the screen and push it off the top once the keyboard leaves less room than that.
                .background { map }
                // The sheet keeps its place when the keyboard opens; its content makes room for the keyboard instead.
                .ignoresSafeArea(.keyboard)
                .mapScope(mapScope)
                .toolbarVisibility(.hidden, for: .navigationBar)
                .onChange(of: isSearching) { _, searching in
                    if searching { withAnimation(animation) { isExpanded = true } }
                }
                .onChange(of: isExpanded) { _, expanded in
                    if !expanded { leaveSearch() }
                }
                .onChange(of: viewModel.pins.map(\.id)) { _, ids in
                    // A search that found nothing leaves the map where it was.
                    if !ids.isEmpty { withAnimation(animation) { position = .automatic } }
                }
                // NOTE: the task runs again each time a pushed page pops; reloading then would move the map and the
                // lists under the user.
                .task { if viewModel.phase != .loaded { await load() } }
                .navigationDestination(for: RestaurantRoute.self) { route in
                    RestaurantDetailView(route: route, restaurants: services.restaurants)
                }
                .navigationDestination(for: ShelfRoute.self) { route in
                    ShelfPageView(route: route, places: viewModel.places(on: route))
                }
                .navigationDestination(for: ListRoute.self) { route in
                    listPage(route)
                }
        }
        // NOTE: read outside the screen's own layout, where the status bar's height doesn't change with the keyboard.
        .onGeometryChange(for: Double.self) { geometry in
            geometry.safeAreaInsets.top
        } action: { inset in
            topInset = inset
        }
    }

    private var sheet: some View {
        ExploreSheet(
            isExpanded: $isExpanded,
            // Only the search field's own keyboard makes the list leave room.
            keyboardTop: isSearching ? keyboardTop : .infinity,
            topInset: topInset
        ) {
            searchBar
        } content: {
            if showsSuggestions {
                ExploreSearchSuggestions(viewModel: viewModel) { place in
                    open(RestaurantRoute(restaurantID: place.restaurantID))
                } onOpenList: { list in
                    open(ListRoute(listID: list.id))
                } onSearch: { text in
                    search(text)
                }
            } else if let result = viewModel.searchResult {
                ExploreSearchResults(result: result)
            } else {
                ExploreLists(viewModel: viewModel, onSeeAll: { path.append($0) }, onRetry: load)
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
        // NOTE: fixed to the resting stop. Following the sheet as it rises would refit the map's region into a
        // sliver and zoom far out.
        .onGeometryChange(for: Double.self) { geometry in
            geometry.size.height * (1 - ExploreSheetPosition.restingTopFraction) + geometry.safeAreaInsets.bottom
        } action: { inset in
            mapBottomInset = inset
        }
        // Laid out from the top of the screen, so the expanded sheet covers the status bar itself.
        .ignoresSafeArea(edges: .top)
    }

    private var searchBar: some View {
        SystemSearchBar(
            text: $viewModel.query,
            isFocused: $isSearching,
            keyboardTop: $keyboardTop,
            prompt: String(localized: "Search restaurants", comment: "Explore: placeholder of the search field"),
            onSubmit: { search(viewModel.query) },
            onCancel: cancelSearch
        )
        // NOTE: the system bar insets its field by 8 points on each side; this lines the field up with the sheet's
        // content.
        .padding(.horizontal, -CGFloat.space200)
    }

    private var map: some View {
        ExploreMap(pins: viewModel.pins, position: $position, scope: mapScope) { place in
            path.append(RestaurantRoute(restaurantID: place.restaurantID))
        }
        .equatable()
        // Keeps the Apple Maps logo, Legal link and automatic framing above the sheet.
        .safeAreaPadding(.bottom, mapBottomInset)
        // NOTE: automatic framing fits the pins' points, not their photos, so without this margin the pins nearest
        // an edge show only half, cut off by the sheet or the status bar.
        .safeAreaPadding(min(pinReach, PlacePin.maxReach))
        .ignoresSafeArea()
        .accessibilityHidden(isExpanded)
        // Hidden under the expanded sheet, the map takes no touches, so no flick on the list can pan it.
        .allowsHitTesting(!isExpanded)
    }

    /// Suggestions stay up after the keyboard goes while what is typed hasn't been searched for, such as on the
    /// way back from a place opened from them.
    private var showsSuggestions: Bool {
        isSearching || (isExpanded && viewModel.hasUnrunQuery)
    }

    private var animation: Animation? {
        reduceMotion ? nil : .snappy
    }

    @ViewBuilder
    private func listPage(_ route: ListRoute) -> some View {
        if let list = viewModel.list(id: route.listID) {
            ListPageView(
                progress: viewModel.progress(of: list),
                keepReading: Array(viewModel.lists.filter { $0.id != list.id }.prefix(2))
            )
        }
    }

    private func load() async {
        await viewModel.load(near: await services.location.current())
    }

    private func search(_ text: String) {
        Task {
            if await viewModel.search(for: text) { showResults() }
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

    /// Lowering the sheet over suggestions closes search, as the close button does, rather than leaving the
    /// keyboard or a half-typed search over the lists. Over a search that ran, it goes back to it.
    private func leaveSearch() {
        if viewModel.hasUnrunQuery || viewModel.searchResult == nil {
            cancelSearch()
        } else {
            isSearching = false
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

#if DEBUG
    #Preview("Light") {
        let services = AppServices.sample()
        ExploreView(services: services)
            .sampleEnvironment(services)
    }

    #Preview("Dark") {
        let services = AppServices.sample()
        ExploreView(services: services)
            .sampleEnvironment(services)
            .preferredColorScheme(.dark)
    }
#endif
