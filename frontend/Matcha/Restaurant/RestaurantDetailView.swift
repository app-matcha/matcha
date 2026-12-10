//
//  RestaurantDetailView.swift
//  Matcha
//

import SwiftUI

struct RestaurantDetailView: View {
    @State private var viewModel: RestaurantDetailViewModel
    @Environment(SavedStore.self) private var savedStore

    init(route: RestaurantRoute) {
        _viewModel = State(initialValue: RestaurantDetailViewModel(route: route))
    }

    var body: some View {
        if let restaurant = viewModel.restaurant {
            let price = String(repeating: "€", count: restaurant.priceLevel)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Color.v2Subtle
                        .frame(height: 340)
                        .overlay {
                            RestaurantPhoto(restaurant: restaurant)
                        }
                        .clipped()
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 16) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(verbatim: restaurant.name)
                                .font(.matchaHeadline)
                                .foregroundStyle(.v2Text)
                                .lineLimit(2)
                                .accessibilityAddTraits(.isHeader)
                            Text(
                                "\(Text(restaurant.cuisine)) · \(price) · \(restaurant.neighbourhood)",
                                comment: "Restaurant detail: cuisine, price level and neighbourhood"
                            )
                            .font(.matchaLabel)
                            .foregroundStyle(.v2Text2)
                        }

                        FlowLayout {
                            if let rating = restaurant.rating {
                                MetaLabel(.rating(rating, reviews: restaurant.reviewCount))
                            }
                            if let distance = restaurant.distance {
                                MetaLabel(.distance(distance))
                            }
                            if let closesAt = restaurant.closesAt {
                                MetaLabel(.openUntil(closesAt))
                            }
                        }

                        if let tasteFit = restaurant.tasteFit {
                            TasteMatchSummary(
                                percent: tasteFit,
                                title: Text(
                                    "\(tasteFit)% your taste",
                                    comment: "Taste match percent on Restaurant detail and in Home card VoiceOver"
                                ),
                                message: restaurant.summary.map { Text($0) } ?? Text(verbatim: "")
                            )
                        }

                        if !restaurant.dishes.isEmpty {
                            SectionHeader(title: LocalizedStringResource(
                                "Popular dishes",
                                comment: "Restaurant detail: section title"
                            ))
                        }
                    }
                    .padding(24)

                    if !restaurant.dishes.isEmpty {
                        ScrollView(.horizontal) {
                            HStack(alignment: .top, spacing: 12) {
                                ForEach(restaurant.dishes) { DishCard(dish: $0) }
                            }
                            .padding(.horizontal, 24)
                        }
                        .scrollIndicators(.hidden)
                        .padding(.bottom, 24)
                    }
                }
            }
            .ignoresSafeArea(edges: .top)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
            .toolbar {
                Button("Save", systemImage: savedStore.isSaved(restaurant.id) ? "bookmark.fill" : "bookmark") {
                    savedStore.toggle(restaurant.id)
                }
            }
            .safeAreaInset(edge: .bottom) {
                ReserveBar(takesBookingsOnTheFork: restaurant.bookingURL != nil) {
                    viewModel.isBookingPresented = true
                }
            }
            .sheet(isPresented: $viewModel.isBookingPresented) {
                BookTableSheet(restaurant: restaurant)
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
