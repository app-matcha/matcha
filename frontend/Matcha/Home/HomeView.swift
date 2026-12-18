//
//  HomeView.swift
//  Matcha
//

import SwiftUI

struct HomeView: View {
    let services: AppServices

    @Environment(SavedStore.self) private var savedStore
    @Environment(AccountStore.self) private var account
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.selectedTab) private var selectedTab
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityVoiceOverEnabled) private var isVoiceOverOn
    @Environment(\.accessibilitySwitchControlEnabled) private var isSwitchControlOn
    @State private var viewModel: DiscoverViewModel
    @State private var path: [RestaurantRoute] = []
    @State private var accountGate: AccountGate?
    @State private var pendingAction: SwipeAction?
    /// The place the undo toast was last shown for.
    @State private var toastRestaurant: Restaurant?

    init(services: AppServices) {
        self.services = services
        _viewModel = State(
            initialValue: DiscoverViewModel(
                restaurants: services.restaurants,
                interactions: services.interactions,
                location: services.location
            )
        )
    }

    /// The card runs full bleed under the navigation bar while the deck shows.
    private var isOnPhoto: Bool {
        viewModel.state == .loading || viewModel.state == .loaded
    }

    /// Assistive tech needs longer to reach the toast's Undo before it goes.
    private var undoToastDuration: Duration {
        isVoiceOverOn || isSwitchControlOn ? .seconds(10) : .seconds(4)
    }

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                switch viewModel.state {
                case .loading: loadingDeck
                case .loaded: deck
                case .empty: emptyState
                case .failed: failedState
                }
            }
            // NOTE: the empty and error states ask for more than the screen's width, which pulled the bar past its
            // margins.
            .containerRelativeFrame(.horizontal)
            .frame(maxHeight: .infinity)
            .background(.v2Bg)
            .toolbar {
                DiscoverTopBar(areaName: viewModel.isNearby ? nil : viewModel.selectedArea?.name) {
                    viewModel.areaPicker.open()
                }
            }
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
            // NOTE: nil kept the loading scheme, leaving the status bar white on the empty and error states.
            .toolbarColorScheme(isOnPhoto ? .dark : colorScheme, for: .navigationBar)
            .navigationDestination(for: RestaurantRoute.self) { route in
                RestaurantDetailView(route: route, restaurants: services.restaurants)
            }
            .sheet(
                isPresented: $viewModel.areaPicker.isPresented,
                onDismiss: { viewModel.areaPicker.didDismiss() },
                content: { AreaPickerSheet(viewModel: viewModel) }
            )
            .locationDeniedAlert(isPresented: $viewModel.areaPicker.isLocationDenied)
            .sheet(item: $accountGate) { gate in
                AccountPromptSheet(gate: gate, auth: services.auth) { accountGate = nil }
            }
            // NOTE: the account prompt waits for the undo toast to go, so it never covers Undo.
            .onChange(of: viewModel.undoRestaurant?.id) { toastID, _ in
                if let saved = viewModel.undoRestaurant { toastRestaurant = saved }
                guard viewModel.undoRestaurant == nil, viewModel.match == nil, let toastRestaurant,
                    toastID == toastRestaurant.id, savedStore.isSaved(toastRestaurant.id),
                    account.claimSavePrompt()
                else { return }
                accountGate = .keepSaves(restaurantName: toastRestaurant.name)
            }
            .fullScreenCover(item: $viewModel.match) { restaurant in
                MatchView(viewModel: viewModel, restaurant: restaurant) {
                    viewModel.match = nil
                    path.append(RestaurantRoute(restaurantID: restaurant.id, startsBooking: true))
                }
            }
        }
        .task {
            await viewModel.refreshIfNeeded()
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            Task { await viewModel.refreshIfNeeded() }
        }
    }

    /// A placeholder card while the first places load.
    private var loadingDeck: some View {
        SwipeDeck(
            cards: [.placeholder(id: "loading")],
            pendingAction: .constant(nil),
            onSwipe: NoAction.run,
            onOpen: NoAction.run
        )
        .safeAreaInset(edge: .bottom, spacing: 0) {
            SwipeActionBar(canRewind: true, onRewind: NoAction.run, onSwipe: NoAction.run)
        }
        .redacted(reason: .placeholder)
        .disabled(true)
    }

    private var deck: some View {
        SwipeDeck(cards: viewModel.cards, pendingAction: $pendingAction) { action, restaurantID in
            viewModel.swipe(action, restaurantID: restaurantID, savedStore: savedStore)
        } onOpen: { restaurant in
            path.append(RestaurantRoute(restaurantID: restaurant.id))
        }
        .overlay(alignment: .top) {
            if viewModel.isOffline {
                OfflineBanner()
                    .padding(.horizontal, .screenMargin)
                    .padding(.top, .space300)
            }
        }
        .toast(item: undoToastItem, duration: undoToastDuration) { _ in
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
        }
        .toast(isPresented: fewerToastPresented) {
            ToastView(
                message: LocalizedStringResource(
                    "We’ll show fewer like this",
                    comment: "Home: toast after asking, on the match screen, for fewer places like that one"
                )
            )
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            SwipeActionBar(canRewind: viewModel.canRewind) {
                withAnimation { viewModel.rewind(savedStore: savedStore) }
            } onSwipe: { action in
                pendingAction = action
            }
        }
    }

    private var emptyState: some View {
        DeckUnavailableView(
            image: .spotEmpty,
            title: Text("You’ve seen every spot!", comment: "Home empty state: title when the deck ran out"),
            message: Text(
                "That’s everything for now. Your saved spots are waiting for you.",
                comment: "Home empty state: message when there is nothing left to show anywhere"
            ),
            actionTitle: Text("See Saved Places", comment: "Home empty state: button that opens the Saved tab")
        ) {
            selectedTab.wrappedValue = .saved
        }
    }

    private var failedState: some View {
        DeckUnavailableView(
            image: .spotError,
            title: Text("Couldn’t load places", comment: "Home error state: title when the deck fails to load"),
            message: Text(
                "Something went wrong on our side. Your saved places are still here.",
                comment: "Home error state: message"
            ),
            actionTitle: Text("Try Again", comment: "Home error state: button that reloads the deck")
        ) {
            Task { await viewModel.retry() }
        }
    }

    /// The undo toast shows for the place just saved, and goes when the toast's time is up.
    private var undoToastItem: Binding<Restaurant.ID?> {
        Binding {
            viewModel.undoRestaurant?.id
        } set: { id in
            if id == nil { viewModel.dismissUndo() }
        }
    }

    private var fewerToastPresented: Binding<Bool> {
        Binding {
            viewModel.isFewerToastPresented
        } set: { isPresented in
            if !isPresented { viewModel.dismissFewerToast() }
        }
    }
}

#if DEBUG
    #Preview("Light") {
        let services = AppServices.sample()
        HomeView(services: services)
            .sampleEnvironment(services)
    }

    #Preview("Dark") {
        let services = AppServices.sample()
        HomeView(services: services)
            .sampleEnvironment(services)
            .preferredColorScheme(.dark)
    }
#endif
