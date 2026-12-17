//
//  ExploreView.swift
//  Matcha
//

import MapKit
import SwiftUI

struct ExploreView: View {
    @Environment(SavedStore.self) private var savedStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var viewModel = ExploreViewModel()
    @State private var path = NavigationPath()
    @State private var isExpanded = false
    @State private var isSearching = false
    @State private var position = MapCameraPosition.region(ExploreMap.lisbon)
    @Namespace private var mapScope

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                ExploreMap(pins: pins, position: $position, scope: mapScope) { place in
                    path.append(RestaurantRoute(restaurantID: place.restaurantID))
                }
                .ignoresSafeArea()
                .overlay(alignment: .top) {
                    if viewModel.searchResult == nil {
                        ExploreFilterBar(filter: $viewModel.filter)
                            .padding(.top, 8)
                    }
                }

                ExploreSheet(isExpanded: $isExpanded) {
                    if let result = viewModel.searchResult {
                        ExploreSearchHeader(result: result) {
                            withAnimation(animation) { viewModel.clearSearch() }
                        }
                    } else {
                        ExploreSearchField { withAnimation(animation) { isSearching = true } }
                    }
                } content: {
                    if let result = viewModel.searchResult {
                        ExploreSearchResults(result: result)
                    } else {
                        ExploreLists(viewModel: viewModel, onShowOnMap: showOnMap)
                    }
                } accessory: {
                    MapUserLocationButton(scope: mapScope)
                        .buttonBorderShape(.circle)
                        .tint(.v2Text)
                }

                if isSearching {
                    ExploreSearchView(viewModel: viewModel) { place in
                        path.append(RestaurantRoute(restaurantID: place.restaurantID))
                    } onOpenList: { list in
                        path.append(ListRoute(listID: list.id))
                    } onClose: {
                        withAnimation(animation) {
                            isSearching = false
                            if viewModel.searchResult != nil { isExpanded = false }
                        }
                    }
                    .transition(.opacity)
                }
            }
            // NOTE: the expanded sheet stops at the safe area, so this fills the status bar above it.
            .overlay(alignment: .top) {
                if isExpanded || isSearching {
                    Color.v2Bg
                        .frame(height: 0)
                        .ignoresSafeArea(edges: .top)
                }
            }
            .mapScope(mapScope)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .onChange(of: pins.map(\.id)) {
                withAnimation(animation) { position = .automatic }
            }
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
        viewModel.pins(savedIDs: savedStore.savedIDs)
    }

    private var animation: Animation? {
        reduceMotion ? nil : .snappy
    }

    private func showOnMap(_ filter: ExploreFilter) {
        withAnimation(animation) {
            viewModel.filter = filter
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
