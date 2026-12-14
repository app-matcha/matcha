//
//  HomeView.swift
//  Matcha
//

import SwiftUI

struct HomeView: View {
    @Environment(SavedStore.self) private var savedStore
    @Environment(AccountStore.self) private var account
    @Environment(\.colorScheme) private var colorScheme
    @State private var viewModel = DiscoverViewModel()
    @State private var path: [RestaurantRoute] = []
    @State private var accountGate: AccountGate?
    @State private var pendingAction: SwipeAction?
    @State private var width: CGFloat = 0
    @ScaledMetric(relativeTo: .largeTitle) private var illustrationHeight = 180.0

    /// The card runs full bleed under the bar while the deck shows.
    private var isOnPhoto: Bool {
        viewModel.state == .loading || viewModel.state == .loaded
    }

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                switch viewModel.state {
                case .loading:
                    SwipeDeck(
                        cards: Array(SampleData.restaurants.prefix(1)),
                        pendingAction: .constant(nil),
                        onSwipe: { _, _ in },
                        onOpen: { _ in }
                    )
                        .safeAreaInset(edge: .bottom, spacing: 0) {
                            SwipeActionBar(canRewind: true, onRewind: {}, onSwipe: { _ in })
                        }
                        .redacted(reason: .placeholder)
                        .disabled(true)
                case .loaded:
                    SwipeDeck(cards: viewModel.cards, pendingAction: $pendingAction) { action, restaurantID in
                        viewModel.swipe(action, restaurantID: restaurantID, savedStore: savedStore)
                    } onOpen: { restaurant in
                        path.append(RestaurantRoute(restaurantID: restaurant.id))
                    }
                    .overlay(alignment: .top) {
                        if viewModel.isOffline {
                            OfflineBanner()
                                .padding(.horizontal, 24)
                                .padding(.top, 12)
                        }
                    }
                    // NOTE: the toast floats over the card's foot, so showing it never resizes the card.
                    .overlay(alignment: .bottom) {
                        if viewModel.undoRestaurant != nil {
                            ToastView(
                                message: LocalizedStringResource(
                                    "Saved for later",
                                    comment: "Home: toast after saving a place from the deck"
                                ),
                                actionTitle: LocalizedStringResource(
                                    "Undo",
                                    comment: "Home: toast button that undoes the save"
                                )
                            ) {
                                withAnimation { viewModel.undoSave(savedStore: savedStore) }
                            }
                            .padding(.horizontal, 24)
                            .padding(.bottom, 16)
                            .transition(.opacity)
                        }
                    }
                    .safeAreaInset(edge: .bottom, spacing: 0) {
                        SwipeActionBar(canRewind: viewModel.canRewind) {
                            withAnimation { viewModel.rewind(savedStore: savedStore) }
                        } onSwipe: { action in
                            pendingAction = action
                        }
                    }
                    .task(id: viewModel.undoRestaurant?.id) {
                        guard viewModel.undoRestaurant != nil,
                              (try? await Task.sleep(for: .seconds(4))) != nil else { return }
                        withAnimation { viewModel.dismissUndo() }
                    }
                case .empty:
                    ContentUnavailableView {
                        Image(.spotEmpty)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: illustrationHeight)
                            .accessibilityHidden(true)
                        Text("You’ve seen every spot nearby!", comment: "Home empty state: title when the deck ran out")
                            .font(.matchaHeadline)
                            .foregroundStyle(.v2Text)
                    } description: {
                        Group {
                            if viewModel.isNearby {
                                Text(
                                    "That’s everything near you for now. Widen your range or try another area.",
                                    comment: "Home empty state: message while the deck follows the user's location"
                                )
                            } else {
                                let area = viewModel.selectedArea?.name ?? ""
                                Text(
                                    "That’s all of \(area) for now. Widen your range or try another area.",
                                    comment: "Home empty state: message; the value is the area name"
                                )
                            }
                        }
                        .font(.matchaBody)
                        .foregroundStyle(.v2Text2)
                    } actions: {
                        VStack {
                            Button(action: viewModel.widenRange) {
                                Text(
                                    "Widen to 2 km",
                                    comment: "Home empty state: button that widens the distance filter"
                                )
                            }
                            .buttonStyle(.matchaPrimary)
                            Button(action: viewModel.pickAnotherArea) {
                                Text(
                                    "Pick another area",
                                    comment: "Home empty state: button that opens the area picker"
                                )
                            }
                            .buttonStyle(.matchaSecondary)
                        }
                        .containerRelativeFrame(.horizontal) { width, _ in width - 48 }
                    }
                    .background(.v2Bg)
                case .failed:
                    ContentUnavailableView {
                        Image(.spotError)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: illustrationHeight)
                            .accessibilityHidden(true)
                        Text("Couldn’t load places", comment: "Home error state: title when the deck fails to load")
                            .font(.matchaHeadline)
                            .foregroundStyle(.v2Text)
                    } description: {
                        Text(
                            "Something went wrong on our side. Your saved places are still here.",
                            comment: "Home error state: message"
                        )
                        .font(.matchaBody)
                        .foregroundStyle(.v2Text2)
                    } actions: {
                        Button {
                            Task { await viewModel.retry() }
                        } label: {
                            Text("Try again", comment: "Home error state: button that reloads the deck")
                        }
                        .buttonStyle(.matchaPrimary)
                        .containerRelativeFrame(.horizontal) { width, _ in width - 48 }
                    }
                    .background(.v2Bg)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.v2Bg)
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    DiscoverTopBar(
                        areaName: viewModel.isNearby ? nil : viewModel.selectedArea?.name,
                        cups: viewModel.balance.cupsThisMonth,
                        onPhoto: isOnPhoto,
                        onPickArea: viewModel.pickAnotherArea
                    )
                    // NOTE: a fixed width, since the bar centres a principal item on its content: sized to fit,
                    // a longer area name shifted the whole bar.
                    .frame(width: max(width - 32, 0))
                }
                .sharedBackgroundVisibility(.hidden)
            }
            // NOTE: the root's default large-title mode reserved a title row under the bar, pushing the card down.
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
            // NOTE: nil kept the loading scheme, leaving the status bar white on the empty and error states.
            .toolbarColorScheme(isOnPhoto ? .dark : colorScheme, for: .navigationBar)
            .navigationDestination(for: RestaurantRoute.self) { RestaurantDetailView(route: $0) }
            .sheet(isPresented: $viewModel.isFiltersPresented) {
                FiltersSheet(viewModel: viewModel)
            }
            .sheet(isPresented: $viewModel.isAreaPickerPresented) {
                AreaPickerSheet(viewModel: viewModel)
            }
            .alert(
                Text("Location is off", comment: "Home: alert title when location access is denied"),
                isPresented: $viewModel.isLocationDenied
            ) {
                Button {
                    if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                } label: {
                    Text("Open Settings", comment: "Home: location alert button that opens the app's settings")
                }
                Button(role: .cancel) {} label: {
                    Text("Not now", comment: "Home: location alert button that closes it")
                }
            } message: {
                Text(
                    "Allow location in Settings to see places near you.",
                    comment: "Home: location alert message"
                )
            }
            .sheet(item: $accountGate) { gate in
                AccountPromptSheet(gate: gate) { accountGate = nil }
            }
            .onChange(of: viewModel.undoRestaurant?.id) { _, savedID in
                guard let saved = viewModel.undoRestaurant, savedID != nil, account.claimSavePrompt() else { return }
                accountGate = .keepSaves(restaurantName: saved.name)
            }
            .fullScreenCover(item: $viewModel.match) { restaurant in
                MatchView(viewModel: viewModel, restaurant: restaurant) {
                    viewModel.match = nil
                    path.append(RestaurantRoute(restaurantID: restaurant.id, startsBooking: true))
                }
            }
        }
        .task {
            // NOTE: the task reruns each time Home reappears; only a deck that never finished loading reloads.
            if viewModel.state == .loading {
                await viewModel.load()
            }
        }
    }
}

#Preview("Light") {
    HomeView()
        .environment(SavedStore())
        .environment(AccountStore())
}

#Preview("Dark") {
    HomeView()
        .environment(SavedStore())
        .environment(AccountStore())
        .preferredColorScheme(.dark)
}
