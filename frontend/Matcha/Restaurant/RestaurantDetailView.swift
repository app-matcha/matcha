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
                            if let photo = restaurant.photos.first {
                                Image(photo)
                                    .resizable()
                                    .scaledToFill()
                            }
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
                            MetaLabel(.rating(restaurant.rating, reviews: restaurant.reviewCount))
                            MetaLabel(.distance(restaurant.distance))
                            MetaLabel(.openUntil(restaurant.closesAt))
                        }

                        TasteMatchSummary(
                            percent: restaurant.tasteFit,
                            title: Text(
                                "\(restaurant.tasteFit)% your taste",
                                comment: "Restaurant detail: taste match title"
                            ),
                            message: Text(restaurant.summary)
                        )

                        SectionHeader(title: LocalizedStringResource(
                            "Popular dishes",
                            comment: "Restaurant detail: section title"
                        ))
                    }
                    .padding(24)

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
