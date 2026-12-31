//
//  ExploreView.swift
//  Matcha
//

import MapKit
import SwiftUI

/// The map with its places, the sheet of lists over it and the search field on top, which opens a page of its own.
struct ExploreView: View {
    let services: AppServices

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var viewModel: ExploreViewModel
    @State private var path = NavigationPath()
    @State private var isSheetRaised = false
    /// True while the search page covers the map. It outlasts the keyboard, so a place opened from the page leads
    /// back to it.
    @State private var isSearchOpen = false
    @State private var isFieldFocused = false
    @State private var mapTopInset = 0.0
    @State private var mapBottomInset = 0.0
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
                // sibling would size the screen.
                .background { map }
                // The keyboard belongs to the search page; the map and the sheet under it stay still.
                .ignoresSafeArea(.keyboard)
                .overlay {
                    if isSearchOpen { searchPage }
                }
                .safeAreaInset(edge: .top, spacing: .space200) { searchField }
                .mapScope(mapScope)
                .toolbarVisibility(.hidden, for: .navigationBar)
                .onChange(of: isFieldFocused) { _, focused in
                    if focused { withAnimation(animation) { isSearchOpen = true } }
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
    }

    private var sheet: some View {
        ExploreSheet(isRaised: $isSheetRaised) {
            if let result = viewModel.searchResult {
                ExploreSearchResults(result: result)
            } else {
                ExploreLists(viewModel: viewModel, onSeeAll: { path.append($0) }, onRetry: load)
            }
        } accessory: {
            MapUserLocationButton(scope: mapScope)
                .buttonBorderShape(.circle)
                .tint(.v2Text)
        }
        .accessibilityHidden(isSearchOpen)
        // VoiceOver's escape gesture.
        .accessibilityAction(.escape) { withAnimation(animation) { isSheetRaised = false } }
        // Read before the map's pins.
        .accessibilitySortPriority(1)
        // NOTE: the resting stop's height, whatever the sheet does. Following the sheet as it rises would refit the
        // map's region into a sliver and zoom far out.
        .onGeometryChange(for: Double.self) { geometry in
            let height = geometry.size.height
            return height - ExploreSheetStops.restingTop(height: height) + geometry.safeAreaInsets.bottom
        } action: { inset in
            mapBottomInset = inset
        }
    }

    private var searchField: some View {
        ExploreSearchField(
            text: $viewModel.query,
            isFocused: $isFieldFocused,
            isSearchOpen: isSearchOpen,
            onSubmit: { search(viewModel.query) },
            onClose: closeSearch
        )
        .onGeometryChange(for: Double.self) { geometry in
            geometry.size.height
        } action: { height in
            mapTopInset = height
        }
    }

    private var searchPage: some View {
        ScrollView {
            ExploreSearchSuggestions(viewModel: viewModel) { place in
                open(RestaurantRoute(restaurantID: place.restaurantID))
            } onOpenList: { list in
                open(ListRoute(listID: list.id))
            } onSearch: { text in
                search(text)
            }
            .padding(.vertical, .space200)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(.v2Bg)
        .accessibilityAction(.escape, closeSearch)
        .transition(.opacity)
    }

    private var map: some View {
        ExploreMap(pins: viewModel.pins, position: $position, scope: mapScope) { place in
            path.append(RestaurantRoute(restaurantID: place.restaurantID))
        }
        .equatable()
        // Automatic framing otherwise puts pins behind the search field.
        .safeAreaPadding(.top, mapTopInset)
        // Keeps the Apple Maps logo, Legal link and automatic framing above the sheet.
        .safeAreaPadding(.bottom, mapBottomInset)
        // NOTE: automatic framing fits the pins' points, not their photos, so without this margin the pins nearest
        // an edge show only half, cut off by the sheet or the status bar.
        .safeAreaPadding(min(pinReach, PlacePin.maxReach))
        .ignoresSafeArea()
        .accessibilityHidden(isSheetRaised || isSearchOpen)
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
            // A page opened while the search was running stays in front, and leads back to the search page.
            guard await viewModel.search(for: text), path.isEmpty else { return }
            isFieldFocused = false
            withAnimation(animation) {
                isSearchOpen = false
                isSheetRaised = false
            }
        }
    }

    /// Lowers the keyboard before a page is pushed, so the push doesn't have to take it away mid-transition.
    private func open(_ route: some Hashable) {
        isFieldFocused = false
        path.append(route)
    }

    private func closeSearch() {
        isFieldFocused = false
        withAnimation(animation) {
            viewModel.clearSearch()
            isSearchOpen = false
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
