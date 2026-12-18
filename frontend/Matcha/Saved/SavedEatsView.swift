//
//  SavedEatsView.swift
//  Matcha
//

import SwiftUI

struct SavedEatsView: View {
    @Environment(SavedStore.self) private var savedStore
    @State private var viewModel = SavedViewModel()
    @State private var path: [RestaurantRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            VStack(alignment: .leading, spacing: 0) {
                if viewModel.showsSearch {
                    SavedSearchField(text: $viewModel.searchText)
                        .padding([.horizontal, .bottom], .screenMargin)
                }

                if viewModel.state == .failed {
                    SavedErrorState {
                        Task { await viewModel.retry(savedStore: savedStore) }
                    }
                    .frame(maxHeight: .infinity)
                } else if viewModel.isEmpty {
                    SavedEmptyState()
                        .frame(maxHeight: .infinity)
                } else if viewModel.searchText.isEmpty {
                    ScrollView {
                        SavedGrid(isLoading: viewModel.state == .loading, restaurants: viewModel.restaurants)
                            .padding([.horizontal, .bottom], .screenMargin)
                    }
                } else {
                    SavedSearchResults(restaurants: viewModel.searchResults, searchText: viewModel.searchText)
                }
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .background(.v2Bg)
            .navigationTitle(Text("Saved", comment: "Saved tab: screen title"))
            .navigationDestination(for: RestaurantRoute.self) { RestaurantDetailView(route: $0) }
        }
        .task(id: LoadID(savedIDs: savedStore.savedIDs, hasRefreshFailed: savedStore.hasRefreshFailed)) {
            await viewModel.load(from: savedStore)
        }
    }

    private struct LoadID: Equatable {
        let savedIDs: [Restaurant.ID]
        let hasRefreshFailed: Bool
    }
}

#Preview {
    SavedEatsView()
        .environment(SavedStore())
}
