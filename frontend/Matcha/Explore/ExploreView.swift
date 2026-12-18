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
    @State private var sheetHeight = 0.0
    @State private var keyboardTop = Double.infinity
    @State private var topInset = 0.0
    /// Half a map pin, with room for its ring and shadow.
    @ScaledMetric(relativeTo: .body) private var pinMargin = 28.0
    @State private var position = MapCameraPosition.region(ExploreMap.lisbon)
    @Namespace private var mapScope

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                ExploreMap(pins: pins, position: $position, scope: mapScope) { place in
                    path.append(RestaurantRoute(restaurantID: place.restaurantID))
                }
                // Keeps the Apple Maps logo, Legal link and automatic framing above the sheet.
                .safeAreaPadding(.bottom, sheetHeight)
                // NOTE: automatic framing fits the pins' points, not their photos, so without this margin the pins
                // nearest an edge show only half, cut off by the sheet or the status bar.
                .safeAreaPadding(pinMargin)
                .ignoresSafeArea()
                .accessibilityHidden(isExpanded)
                // Hidden under the expanded sheet, the map takes no touches, so no flick on the list can pan it.
                .allowsHitTesting(!isExpanded)

                ExploreSheet(
                    isExpanded: $isExpanded,
                    visibleHeight: $sheetHeight,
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
                            path.append(RestaurantRoute(restaurantID: place.restaurantID))
                        } onOpenList: { list in
                            path.append(ListRoute(listID: list.id))
                        } onSearch: {
                            isSearching = false
                            withAnimation(animation) { isExpanded = false }
                        }
                    } else if let result = viewModel.searchResult {
                        ExploreSearchResults(result: result)
                    } else {
                        ExploreLists(viewModel: viewModel, onShowOnMap: showOnMap) {
                            await viewModel.load(near: await LocationService.shared.current())
                        }
                    }
                } accessory: {
                    MapUserLocationButton(scope: mapScope)
                        .buttonBorderShape(.circle)
                        .tint(.v2Text)
                }
                .accessibilityAction(.escape) { if isSearching { cancelSearch() } }
                // Laid out from the top of the screen, so the expanded sheet covers the status bar itself.
                .ignoresSafeArea(edges: .top)
                // NOTE: the sheet keeps its stops when the keyboard opens, so it doesn't jump up and drop back down;
                // the content gets room for the keyboard instead.
                .ignoresSafeArea(.keyboard)
            }
            .onGeometryChange(for: Double.self) { $0.safeAreaInsets.top } action: { topInset = $0 }
            .mapScope(mapScope)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .onChange(of: isSearching) { _, searching in
                guard searching else { return }
                // A shelf's name in the field is a label, not something typed, so typing starts from an empty field.
                if viewModel.searchResult?.isShelf == true { viewModel.clearSearch() }
                withAnimation(animation) { isExpanded = true }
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
            .task { await viewModel.load(near: await LocationService.shared.current()) }
            .navigationDestination(for: RestaurantRoute.self) { RestaurantDetailView(route: $0) }
            .navigationDestination(for: ListRoute.self) { route in
                if let list = viewModel.list(id: route.listID) {
                    ListPageView(
                        progress: viewModel.progress(of: list),
                        keepReading: Array(viewModel.lists.filter { $0.id != list.id }.prefix(2))
                    )
                }
            }
        }
    }

    private var pins: [ListPlace] {
        viewModel.pins()
    }

    private var animation: Animation? {
        reduceMotion ? nil : .snappy
    }

    private func submit() {
        Task {
            await viewModel.submit()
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

    private func showOnMap(title: String, places: [ListPlace]) {
        withAnimation(animation) {
            viewModel.showShelf(title: title, places: places)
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
