//
//  RestaurantDetailView.swift
//  Matcha
//

import SwiftUI

struct RestaurantDetailView: View {
    @State private var viewModel: RestaurantDetailViewModel
    @State private var pendingBooking: Booking?
    @Environment(SavedStore.self) private var savedStore
    @Environment(AccountStore.self) private var account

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
                ReserveBar(slot: viewModel.nextSlot) { viewModel.isBookingPresented = true }
            }
            // NOTE: Booked presents from onDismiss; presenting while the sheet is still dismissing is dropped.
            .sheet(isPresented: $viewModel.isBookingPresented) {
                viewModel.confirmedBooking = pendingBooking
                pendingBooking = nil
            } content: {
                // NOTE: a guest sees the account prompt first; once they have an account it becomes the booking.
                if account.isGuest {
                    AccountPromptSheet(gate: .book(
                        restaurantName: restaurant.name,
                        time: viewModel.nextSlot?.date(on: .now)
                    )) {}
                } else {
                    BookTableSheet(restaurant: restaurant) { booking in
                        pendingBooking = booking
                        viewModel.isBookingPresented = false
                    }
                }
            }
            .fullScreenCover(item: $viewModel.confirmedBooking) { booking in
                BookedView(booking: booking, restaurant: restaurant) { viewModel.confirmedBooking = nil }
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
    .environment(AccountStore())
}

#Preview("Dark") {
    NavigationStack {
        RestaurantDetailView(route: RestaurantRoute(restaurantID: "forno-da-graca"))
    }
    .environment(SavedStore())
    .environment(AccountStore())
    .preferredColorScheme(.dark)
}
