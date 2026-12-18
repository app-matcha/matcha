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
            Group {
                if viewModel.state == .failed {
                    SavedErrorState {
                        Task { await viewModel.retry(savedStore: savedStore) }
                    }
                } else if viewModel.isEmpty {
                    SavedEmptyState()
                } else if viewModel.searchText.isEmpty {
                    ScrollView {
                        SavedGrid(
                            isLoading: viewModel.state == .loading, restaurants: viewModel.restaurants, onRemove: remove
                        )
                        .padding([.horizontal, .bottom], .screenMargin)
                    }
                } else {
                    SavedSearchResults(
                        restaurants: viewModel.searchResults,
                        searchText: viewModel.searchText,
                        onRemove: remove
                    )
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.v2Bg)
            .modifier(SavedSearch(isEnabled: viewModel.showsSearch, text: $viewModel.searchText))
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

    private struct SavedSearch: ViewModifier {
        let isEnabled: Bool
        @Binding var text: String

        func body(content: Content) -> some View {
            if isEnabled {
                content.searchable(
                    text: $text,
                    prompt: Text("Search saved places", comment: "Saved tab: search field prompt")
                )
            } else {
                content
            }
        }
    }

    private func remove(_ id: Restaurant.ID) {
        viewModel.remove(id, from: savedStore)
    }
}

#Preview {
    SavedEatsView()
        .environment(SavedStore())
}
