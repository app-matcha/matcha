//
//  RestaurantDetailView.swift
//  Matcha
//

import SwiftUI

struct RestaurantDetailView: View {
    @State private var viewModel: RestaurantDetailViewModel
    @Environment(SavedStore.self) private var savedStore
    @State private var viewer: PhotoViewerItem?
    @State private var isDishGridShown = false

    @State private var isPastHero = false
    @Namespace private var photoTransition

    private static let shelfLimit = 6
    static let heroHeight = 360.0

    private func showsBar(_ restaurant: Restaurant) -> Bool {
        isPastHero || restaurant.photoCount == 0
    }

    @Environment(\.openURL) private var openURL
    @ScaledMetric(relativeTo: .body) private var dishWidth = 140.0

    init(route: RestaurantRoute) {
        _viewModel = State(initialValue: RestaurantDetailViewModel(route: route))
    }

    var body: some View {
        if let restaurant = viewModel.restaurant {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if restaurant.photoCount > 0 {
                        RestaurantPhotoPager(restaurant: restaurant, transition: photoTransition) { index in
                            viewer = .photos(index)
                        }
                    }

                    VStack(alignment: .leading, spacing: 24) {
                        Header(restaurant: restaurant)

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
                    .padding(.vertical, 24)

                    if !restaurant.dishes.isEmpty {
                        ScrollView(.horizontal) {
                            HStack(alignment: .top, spacing: 16) {
                                ForEach(restaurant.dishes.prefix(Self.shelfLimit)) { dish in
                                    DishButton(dish: dish, transition: photoTransition) { viewer = .dish($0.id) }
                                        .frame(width: dishWidth)
                                }
                            }
                            .padding(.horizontal, .screenMargin)
                        }
                        .scrollIndicators(.hidden)
                        .padding(.bottom, 24)
                    }

                    if !restaurant.menuPhotoURLs.isEmpty {
                        SectionHeader(
                            title: LocalizedStringResource("On the menu", comment: "Restaurant detail: section title"),
                            trailing: restaurant.menuURL.map { _ in
                                Text("Full menu", comment: "Restaurant detail: opens the restaurant's menu page")
                            },
                            action: restaurant.menuURL.map { url in { openURL(url) } }
                        )
                        .padding(.horizontal, .screenMargin)
                        .padding(.bottom, 16)
                        MenuSection(photoURLs: restaurant.menuPhotoURLs, transition: photoTransition) { index in
                            viewer = .menu(index)
                        }
                        .padding(.bottom, 24)
                    } else if let menuURL = restaurant.menuURL {
                        LinkRow(
                            systemImage: "menucard.fill",
                            text: Text("Full menu", comment: "Restaurant detail: opens the restaurant's menu page")
                        ) { openURL(menuURL) }
                        .linkCard()
                        .padding(.horizontal, .screenMargin)
                        .padding(.bottom, 24)
                    }

                    if !restaurant.address.isEmpty || ContactCard.phoneURL(restaurant.phone) != nil {
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(
                                title: LocalizedStringResource(
                                    "When & where",
                                    comment: "Restaurant detail: section title"
                                ))
                            ContactCard(restaurant: restaurant)
                        }
                        .padding(.horizontal, .screenMargin)
                        .padding(.bottom, 32)
                    }
                }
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
            .toolbar {
                let isSaved = savedStore.isSaved(restaurant.id)
                Button {
                    savedStore.toggle(restaurant.id)
                } label: {
                    Label {
                        if isSaved {
                            Text("Saved", comment: "Restaurant detail: save button label once saved")
                        } else {
                            Text("Save", comment: "Restaurant detail: VoiceOver label of the save button")
                        }
                    } icon: {
                        Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                    }
                }
                .tint(isSaved ? .v2Primary : nil)
                .accessibilityAddTraits(isSaved ? .isSelected : [])
                if let url = restaurant.appleMapsURL {
                    ShareLink(
                        item: url,
                        subject: Text(verbatim: restaurant.name),
                        preview: SharePreview(restaurant.name)
                    ) {
                        Label {
                            Text("Share", comment: "Restaurant detail: shares the place")
                        } icon: {
                            Image(systemName: "square.and.arrow.up")
                        }
                    }
                }
            }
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
    }

    private struct Header: View {
        let restaurant: Restaurant

        var body: some View {
            VStack(alignment: .leading, spacing: 12) {
                Text(verbatim: restaurant.name)
                    .font(.matchaTitle)
                    .foregroundStyle(.v2Text)
                    .lineLimit(2)
                    .accessibilityAddTraits(.isHeader)

                if restaurant.rating != nil || restaurant.priceRange != nil || restaurant.priceLevel > 0
                    || !restaurant.cuisineTags.isEmpty
                {
                    RestaurantMetaLine(restaurant: restaurant)
                }

                if !restaurant.neighbourhood.isEmpty {
                    HStack(spacing: 12) {
                        Image(systemName: "mappin.circle.fill")
                            .foregroundStyle(.v2Sky)
                            .accessibilityHidden(true)
                        Text(verbatim: restaurant.neighbourhood)
                            .foregroundStyle(.v2Text)
                    }
                    .font(.matchaBodyStrong)
                }

                if let status = OpeningStatus(hours: restaurant.hours, at: .now) {
                    OpeningHoursRow(hours: restaurant.hours, status: status)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        RestaurantDetailView(route: RestaurantRoute(restaurantID: "forno-da-graca"))
    }
    .environment(SavedStore())
}

#Preview("Dark") {
    NavigationStack {
        RestaurantDetailView(route: RestaurantRoute(restaurantID: "forno-da-graca"))
    }
    .environment(SavedStore())
    .preferredColorScheme(.dark)
}
