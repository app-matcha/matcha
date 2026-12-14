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

    private static let shelfLimit = 6

    @Environment(\.openURL) private var openURL
    @ScaledMetric(relativeTo: .body) private var dishWidth = 140.0

    init(route: RestaurantRoute) {
        _viewModel = State(initialValue: RestaurantDetailViewModel(route: route))
    }

    var body: some View {
        if let restaurant = viewModel.restaurant {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PhotoPager(restaurant: restaurant) { viewer = .photos($0) }

                    VStack(alignment: .leading, spacing: 24) {
                        Header(restaurant: restaurant)

                        Button {
                            viewModel.isBookingPresented = true
                        } label: {
                            Text("Book a table", comment: "Restaurant detail: opens the booking drawer")
                        }
                        .buttonStyle(.matchaPrimary)

                        if !restaurant.dishes.isEmpty {
                            let hidden = restaurant.dishes.count > Self.shelfLimit
                            SectionHeader(
                                title: LocalizedStringResource(
                                    "What to order",
                                    comment: "Restaurant detail: section title"
                                ),
                                trailing: hidden ? Text(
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
                                    DishButton(dish: dish) { viewer = .dish($0.id) }
                                        .frame(width: dishWidth)
                                }
                            }
                            .padding(.horizontal, .screenMargin)
                        }
                        .scrollIndicators(.hidden)
                        .padding(.bottom, 24)
                    }

                    if !restaurant.menuPhotoURLs.isEmpty || restaurant.menuURL != nil {
                        SectionHeader(
                            title: LocalizedStringResource("On the menu", comment: "Restaurant detail: section title"),
                            trailing: restaurant.menuURL.map { _ in
                                Text("Full menu", comment: "Restaurant detail: opens the restaurant's menu page")
                            },
                            action: restaurant.menuURL.map { url in { openURL(url) } }
                        )
                            .padding(.horizontal, .screenMargin)
                            .padding(.bottom, 16)
                        if !restaurant.menuPhotoURLs.isEmpty {
                            MenuSection(photoURLs: restaurant.menuPhotoURLs)
                                .padding(.bottom, 24)
                        }
                    }

                    if !restaurant.address.isEmpty || !restaurant.phone.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: LocalizedStringResource(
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
            .ignoresSafeArea(edges: .top)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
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
                if let url = restaurant.mapsURL {
                    ShareLink(item: url, subject: Text(verbatim: restaurant.name)) {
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
                DishGridView(restaurant: restaurant) { viewer = .dish($0.id) }
            }
            .fullScreenCover(item: $viewer) { viewer in
                PhotoViewerCover(restaurant: restaurant, item: viewer)
            }
            .task { await viewModel.load() }
        } else if viewModel.isLoading {
            ProgressView()
                .task { await viewModel.load() }
        } else {
            ContentUnavailableView {
                Label {
                    Text("Couldn’t load places", comment: "Restaurant detail: title when the place can't be found")
                } icon: {
                    Image(.spotError)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 160)
                        .accessibilityHidden(true)
                }
            }
        }
    }

    private struct PhotoPager: View {
        let restaurant: Restaurant
        let onOpen: (Int) -> Void

        @State private var selection = 0

        var body: some View {
            TabView(selection: $selection) {
                ForEach(0..<max(restaurant.photoCount, 1), id: \.self) { index in
                    Button {
                        onOpen(index)
                    } label: {
                        Color.v2Subtle
                            .overlay { RestaurantPhoto(restaurant: restaurant, index: index) }
                            .clipped()
                    }
                    .buttonStyle(.plain)
                    .disabled(restaurant.photoCount == 0)
                    .accessibilityLabel(Text("Photos", comment: "Restaurant detail: VoiceOver label of the top photo"))
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 360)
            .overlay(alignment: .bottom) {
                if restaurant.photoCount > 1 {
                    Button {
                        onOpen(selection)
                    } label: {
                        Text(
                            "See all \(restaurant.photoCount) photos",
                            comment: "Restaurant detail: opens every photo full screen, e.g. See all 23 photos"
                        )
                        .font(.matchaBodyStrong)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(.black.opacity(0.5), in: .capsule)
                    }
                    .padding(.bottom, 12)
                }
            }
            .onAppear { PhotoLoader.shared.prefetch(restaurant.photoURLs) }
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

                MetaLine(restaurant: restaurant)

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

    private struct MetaLine: View {
        let restaurant: Restaurant

        var body: some View {
            let price = restaurant.priceRange.map {
                Text("\($0) per person", comment: "Restaurant detail: price range per person, e.g. €15–20")
            } ?? Text(verbatim: String(repeating: "€", count: restaurant.priceLevel))
            let cuisine = restaurant.cuisineTags.first.map { Text(verbatim: $0) }
            let parts = [cuisine, price].compactMap(\.self)
            HStack(spacing: 6) {
                if let rating = restaurant.rating {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.v2Butter)
                        .accessibilityHidden(true)
                    Text(rating, format: .number.precision(.fractionLength(1)))
                        .foregroundStyle(.v2Text)
                    Text(verbatim: "·")
                }
                ForEach(parts.indices, id: \.self) { index in
                    if index > 0 { Text(verbatim: "·") }
                    parts[index]
                }
            }
            .font(.matchaBody)
            .foregroundStyle(.v2Text2)
            .accessibilityElement(children: .combine)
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
