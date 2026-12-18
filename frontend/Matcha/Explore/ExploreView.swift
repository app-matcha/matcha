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
    @State private var keyboardBottom = 0.0
    @State private var restingBottom = 0.0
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
                .ignoresSafeArea()
                .accessibilityHidden(isExpanded)

                ExploreSheet(
                    isExpanded: $isExpanded,
                    visibleHeight: $sheetHeight,
                    contentBottomInset: isSearching ? keyboardHeight : 0
                ) {
                    SystemSearchBar(
                        text: $viewModel.query,
                        isFocused: $isSearching,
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
                // NOTE: the sheet keeps its stops when the keyboard opens, so it doesn't jump up and drop back down;
                // the content gets room for the keyboard instead.
                .ignoresSafeArea(.keyboard)
            }
            // Two probes that differ only by the keyboard, giving how much of the screen it covers.
            .background {
                Color.clear
                    .onGeometryChange(for: Double.self) { $0.safeAreaInsets.bottom } action: { keyboardBottom = $0 }
                Color.clear
                    .ignoresSafeArea(.keyboard)
                    .onGeometryChange(for: Double.self) { $0.safeAreaInsets.bottom } action: { restingBottom = $0 }
            }
            .mapScope(mapScope)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .onChange(of: isSearching) { _, searching in
                if searching { withAnimation(animation) { isExpanded = true } }
            }
            // Clearing the field of a search that ran takes its pins off the map too.
            .onChange(of: viewModel.query) { _, query in
                if query.isEmpty && !isSearching && viewModel.searchResult != nil {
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

    private var keyboardHeight: Double {
        max(0, keyboardBottom - restingBottom)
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
