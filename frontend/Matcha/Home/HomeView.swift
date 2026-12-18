//
//  HomeView.swift
//  Matcha
//

import SwiftUI

struct HomeView: View {
    @Environment(SavedStore.self) private var savedStore
    @Environment(AccountStore.self) private var account
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.selectedTab) private var selectedTab
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityVoiceOverEnabled) private var isVoiceOverOn
    @Environment(\.accessibilitySwitchControlEnabled) private var isSwitchControlOn
    @State private var viewModel = DiscoverViewModel()
    @State private var path: [RestaurantRoute] = []
    @State private var accountGate: AccountGate?
    @State private var pendingAction: SwipeAction?
    /// The place the undo toast was last shown for.
    @State private var toastRestaurant: Restaurant?
    @ScaledMetric(relativeTo: .largeTitle) private var illustrationHeight = 180.0

    /// The card runs full bleed under the bar while the deck shows.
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
                                .padding(.horizontal, .screenMargin)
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
                            .padding(.horizontal, .screenMargin)
                            .padding(.bottom, 16)
                            .transition(.opacity)
                        } else if viewModel.isFewerToastPresented {
                            ToastView(
                                message: LocalizedStringResource(
                                    "We’ll show fewer like this",
                                    comment:
                                        "Home: toast after asking, on the match screen, for fewer places like that one"
                                )
                            )
                            .padding(.horizontal, .screenMargin)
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
                            (try? await Task.sleep(for: undoToastDuration)) != nil
                        else { return }
                        withAnimation { viewModel.dismissUndo() }
                    }
                case .empty:
                    ContentUnavailableView {
                        Image(.spotEmpty)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: illustrationHeight)
                            .accessibilityHidden(true)
                        Text("You’ve seen every spot!", comment: "Home empty state: title when the deck ran out")
                            .font(.matchaHeadline)
                            .foregroundStyle(.v2Text)
                    } description: {
                        Text(
                            "That’s everything for now. Your saved spots are waiting for you.",
                            comment: "Home empty state: message when there is nothing left to show anywhere"
                        )
                        .font(.matchaBody)
                        .foregroundStyle(.v2Text2)
                    } actions: {
                        Button {
                            selectedTab.wrappedValue = .saved
                        } label: {
                            Text("See Saved Places", comment: "Home empty state: button that opens the Saved tab")
                        }
                        .buttonStyle(.matchaPrimary)
                        .containerRelativeFrame(.horizontal) { width, _ in width - 2 * .screenMargin }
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
                            Text("Try Again", comment: "Home error state: button that reloads the deck")
                        }
                        .buttonStyle(.matchaPrimary)
                        .containerRelativeFrame(.horizontal) { width, _ in width - 2 * .screenMargin }
                    }
                    .background(.v2Bg)
                }
            }
            // NOTE: the empty and error states ask for more than the screen's width, which pulled the bar past its
            // margins.
            .containerRelativeFrame(.horizontal)
            .frame(maxHeight: .infinity)
            .background(.v2Bg)
            .safeAreaInset(edge: .top, spacing: 0) {
                DiscoverTopBar(
                    areaName: viewModel.isNearby ? nil : viewModel.selectedArea?.name,
                    onPhoto: isOnPhoto,
                    onPickArea: viewModel.pickAnotherArea
                )
                .frame(minHeight: 44)
                .padding(.horizontal, .screenMargin)
            }
            .toolbarVisibility(.hidden, for: .navigationBar)
            // NOTE: nil kept the loading scheme, leaving the status bar white on the empty and error states.
            .toolbarColorScheme(isOnPhoto ? .dark : colorScheme, for: .navigationBar)
            .navigationDestination(for: RestaurantRoute.self) { RestaurantDetailView(route: $0) }
            .sheet(
                isPresented: $viewModel.isAreaPickerPresented,
                onDismiss: { viewModel.areaPickerDidDismiss() },
                content: { AreaPickerSheet(viewModel: viewModel) }
            )
            .alert(
                Text("Location Is Off", comment: "Home: alert title when location access is denied"),
                isPresented: $viewModel.isLocationDenied
            ) {
                Button {
                    if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                } label: {
                    Text("Open Settings", comment: "Home: location alert button that opens the app's settings")
                }
                Button(role: .cancel) {
                } label: {
                    Text("Not Now", comment: "Home: location alert button that closes it")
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
        .task(id: viewModel.isFewerToastPresented) {
            guard viewModel.isFewerToastPresented,
                (try? await Task.sleep(for: .seconds(4))) != nil
            else { return }
            withAnimation { viewModel.dismissFewerToast() }
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            Task { await viewModel.refreshIfNeeded() }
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
