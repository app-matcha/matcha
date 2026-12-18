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
    @State private var sheetHeight = 0.0
    @State private var position = MapCameraPosition.region(ExploreMap.lisbon)
    @Namespace private var mapScope

    init(services: AppServices) {
        self.services = services
        _viewModel = State(initialValue: ExploreViewModel(service: services.lists))
    }

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                ExploreMap(pins: pins, position: $position, scope: mapScope) { place in
                    path.append(RestaurantRoute(restaurantID: place.restaurantID))
                }
                // Keeps the Apple Maps logo, Legal link and automatic framing above the sheet.
                .safeAreaPadding(.bottom, sheetHeight)
                .ignoresSafeArea()
                .accessibilityHidden(isExpanded || isSearching)

                sheet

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
            .task { await load() }
            .navigationDestination(for: RestaurantRoute.self) { route in
                RestaurantDetailView(route: route, restaurants: services.restaurants)
            }
            .navigationDestination(for: ListRoute.self) { route in
                listPage(route)
            }
        }
    }

    private var pins: [ListPlace] {
        viewModel.pins()
    }

    private var animation: Animation? {
        reduceMotion ? nil : .snappy
    }

    private var sheet: some View {
        ExploreSheet(isExpanded: $isExpanded, visibleHeight: $sheetHeight) {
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
                ExploreLists(viewModel: viewModel, onShowOnMap: showOnMap, onRetry: load)
            }
        } accessory: {
            MapUserLocationButton(scope: mapScope)
                .buttonBorderShape(.circle)
                .tint(.v2Text)
        }
        .accessibilityHidden(isSearching)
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

    private func showOnMap(title: String, places: [ListPlace]) {
        withAnimation(animation) {
            viewModel.showShelf(title: title, places: places)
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
