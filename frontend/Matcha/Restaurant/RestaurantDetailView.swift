//
//  RestaurantDetailView.swift
//  Matcha
//

import SwiftUI

struct RestaurantDetailView: View {
    @State private var viewModel: RestaurantDetailViewModel
    @State private var viewer: PhotoViewerItem?
    @State private var isDishGridShown = false

    @State private var isPastHero = false
    @Namespace private var photoTransition

    @Environment(\.openURL) private var openURL
    @ScaledMetric(relativeTo: .body) private var dishWidth = 140.0

    init(route: RestaurantRoute, restaurants: any RestaurantService) {
        _viewModel = State(initialValue: RestaurantDetailViewModel(route: route, restaurants: restaurants))
    }

    var body: some View {
        if let restaurant = viewModel.restaurant {
            ScrollView {
                content(restaurant)
            }
            .background(.v2Bg)
            .onScrollGeometryChange(for: Bool.self) { geometry in
                geometry.contentOffset.y + geometry.contentInsets.top > Self.heroHeight - 120
            } action: { _, past in
                isPastHero = past
            }
            .ignoresSafeArea(edges: restaurant.photoCount > 0 ? .top : [])
            .navigationTitle(Text(verbatim: restaurant.name))
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackgroundVisibility(showsBar(restaurant) ? .automatic : .hidden, for: .navigationBar)
            .toolbar {
                // NOTE: the title stays set for VoiceOver and the back menu; this only hides it over the photo.
                ToolbarItem(placement: .principal) {
                    Text(verbatim: restaurant.name)
                        .font(.headline)
                        .lineLimit(1)
                        .opacity(showsBar(restaurant) ? 1 : 0)
                        .accessibilityHidden(true)
                }
            }
            .toolbar { actions(restaurant) }
            .sheet(isPresented: $viewModel.isBookingPresented) {
                BookingDrawer(restaurant: restaurant)
            }
            .navigationDestination(isPresented: $isDishGridShown) {
                DishGridView(restaurant: restaurant, transition: photoTransition) { viewer = .dish($0.id) }
            }
            .fullScreenCover(item: $viewer) { viewer in
                PhotoViewerCover(restaurant: restaurant, item: viewer)
                    .navigationTransition(.zoom(sourceID: viewer, in: photoTransition))
            }
            .task { await viewModel.load() }
        } else if viewModel.isLoading {
            ProgressView()
                .task { await viewModel.load() }
        } else {
            failedState
        }
    }

    private var failedState: some View {
        ContentUnavailableView {
            Label {
                Text("Couldn’t load this place", comment: "Restaurant detail: title when the place fails to load")
            } icon: {
                Image(.spotError)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 160)
                    .accessibilityHidden(true)
            }
        } description: {
            Text(
                "Check your connection and try again.",
                comment: "Restaurant detail: message when the place fails to load"
            )
        } actions: {
            Button {
                Task { await viewModel.retry() }
            } label: {
                Text(
                    "Try again",
                    comment: "Restaurant detail: button that reloads the place after it failed to load"
                )
            }
            .buttonStyle(.matchaPrimary)
            .containerRelativeFrame(.horizontal) { width, _ in width - 2 * .screenMargin }
        }
    }

    private func content(_ restaurant: Restaurant) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if restaurant.photoCount > 0 {
                RestaurantPhotoPager(restaurant: restaurant, transition: photoTransition) { index in
                    viewer = .photos(index)
                }
            }

            VStack(alignment: .leading, spacing: .space600) {
                RestaurantHeader(restaurant: restaurant)

                RestaurantBookingButton(restaurant: restaurant) { viewModel.isBookingPresented = true }

                if !restaurant.dishes.isEmpty {
                    let hidden = restaurant.dishes.count > Self.shelfLimit
                    SectionHeader(
                        title: LocalizedStringResource(
                            "What to order",
                            comment: "Restaurant detail: section title"
                        ),
                        trailing: hidden
                            ? Text(
                                "See all \(restaurant.dishes.count)",
                                comment: "Restaurant detail: opens every dish, e.g. See all 14"
                            ) : nil,
                        action: hidden ? { isDishGridShown = true } : nil
                    )
                }
            }
            .padding(.horizontal, .screenMargin)
            .padding(.vertical, .space600)

            dishShelf(restaurant)

            menuSection(restaurant)

            whereSection(restaurant)
        }
    }

    @ViewBuilder
    private func dishShelf(_ restaurant: Restaurant) -> some View {
        if !restaurant.dishes.isEmpty {
            ScrollView(.horizontal) {
                HStack(alignment: .top, spacing: .space400) {
                    ForEach(restaurant.dishes.prefix(Self.shelfLimit)) { dish in
                        DishButton(dish: dish, transition: photoTransition) { viewer = .dish($0.id) }
                            .frame(width: dishWidth)
                    }
                }
                .padding(.horizontal, .screenMargin)
            }
            .scrollIndicators(.hidden)
            .padding(.bottom, .space600)
        }
    }

    @ViewBuilder
    private func menuSection(_ restaurant: Restaurant) -> some View {
        if !restaurant.menuPhotoURLs.isEmpty {
            SectionHeader(
                title: LocalizedStringResource("On the menu", comment: "Restaurant detail: section title"),
                trailing: restaurant.menuURL.map { _ in
                    Text("Full menu", comment: "Restaurant detail: opens the restaurant's menu page")
                },
                action: restaurant.menuURL.map { url in { openURL(url) } }
            )
            .padding(.horizontal, .screenMargin)
            .padding(.bottom, .space400)
            MenuSection(photoURLs: restaurant.menuPhotoURLs, transition: photoTransition) { index in
                viewer = .menu(index)
            }
            .padding(.bottom, .space600)
        } else if let menuURL = restaurant.menuURL {
            LinkRow(
                systemImage: "menucard.fill",
                text: Text("Full menu", comment: "Restaurant detail: opens the restaurant's menu page")
            ) { openURL(menuURL) }
            .linkCard()
            .padding(.horizontal, .screenMargin)
            .padding(.bottom, .space600)
        }
    }

    @ViewBuilder
    private func whereSection(_ restaurant: Restaurant) -> some View {
        if !restaurant.address.isEmpty || ContactCard.phoneURL(restaurant.phone) != nil {
            VStack(alignment: .leading, spacing: .space400) {
                SectionHeader(
                    title: LocalizedStringResource(
                        "When & where",
                        comment: "Restaurant detail: section title"
                    ))
                ContactCard(restaurant: restaurant)
            }
            .padding(.horizontal, .screenMargin)
            .padding(.bottom, .space800)
        }
    }

    @ViewBuilder
    private func actions(_ restaurant: Restaurant) -> some View {
        RestaurantSaveButton(restaurantID: restaurant.id)
        if let url = restaurant.appleMapsURL {
            ShareLink(
                item: url,
                subject: Text(verbatim: restaurant.name),
                preview: SharePreview(restaurant.name)
            )
        }
    }

    private static let shelfLimit = 6
    static let heroHeight = 360.0

    private func showsBar(_ restaurant: Restaurant) -> Bool {
        isPastHero || restaurant.photoCount == 0
    }
}

#if DEBUG
    #Preview {
        let services = AppServices.sample()
        NavigationStack {
            RestaurantDetailView(
                route: RestaurantRoute(restaurantID: "forno-da-graca"), restaurants: services.restaurants)
        }
        .sampleEnvironment(services)
    }

    #Preview("Dark") {
        let services = AppServices.sample()
        NavigationStack {
            RestaurantDetailView(
                route: RestaurantRoute(restaurantID: "forno-da-graca"), restaurants: services.restaurants)
        }
        .sampleEnvironment(services)
        .preferredColorScheme(.dark)
    }
#endif
