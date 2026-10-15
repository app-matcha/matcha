//
//  ManageBookingView.swift
//  Matcha
//

import SwiftUI

struct ManageBookingView: View {
    @Binding var booking: Booking
    let restaurant: Restaurant
    let onCancelled: () -> Void

    @State private var isRescheduling = false
    @State private var viewModel = ManageBookingViewModel()

    var body: some View {
        let day = BookingDay(id: Calendar.current.startOfDay(for: booking.date))
        let people = Text("\(booking.people) people", comment: "Your booking: party size row")
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                RestaurantCard(
                    restaurant: restaurant,
                    subtitle: Text(
                        "\(Text(day.title)) · \(booking.date, format: .dateTime.hour().minute()) · \(people)",
                        comment: "Your booking: booking summary; the values are the day, the time and the party size"
                    )
                )

                VStack(alignment: .leading, spacing: 16) {
                    DetailRow(symbol: "calendar", tint: .v2SkyTint, tile: .v2Sky) {
                        Text(
                            "\(Text(day.title)), \(booking.date, format: .dateTime.hour().minute())",
                            comment: "Your booking: date row; the values are the day and the time"
                        )
                    }
                    DetailRow(symbol: "person.2.fill", tint: .v2SkyTint, tile: .v2Sky) {
                        Text("\(booking.people) people", comment: "Your booking: party size row")
                    }
                    DetailRow(symbol: "mappin", tint: .v2PrimaryTint, tile: .v2Primary) {
                        Text(verbatim: restaurant.address)
                    }
                    if let phoneURL = URL(string: "tel:\(restaurant.phone.filter { !$0.isWhitespace })") {
                        Link(destination: phoneURL) {
                            DetailRow(symbol: "phone.fill", tint: .v2MatchaTint, tile: .v2Matcha) {
                                Text(verbatim: restaurant.phone)
                                    .foregroundStyle(.v2Text)
                            }
                        }
                    }
                }
                .font(.matchaBodyStrong)
                .foregroundStyle(.v2Text)
            }
            .padding(24)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                if viewModel.cancelFailed {
                    InlineNotice(
                        systemImage: "calendar.badge.exclamationmark",
                        message: LocalizedStringResource(
                            "Couldn’t cancel your booking. Try again.",
                            comment: "Your booking: notice when cancelling the booking fails"
                        )
                    )
                }

                Button {
                    isRescheduling = true
                } label: {
                    Text("Change time", comment: "Your booking: primary button that reopens the booking sheet")
                }
                .buttonStyle(.matchaPrimary)

                Button(role: .destructive, action: cancel) {
                    Text("Cancel booking", comment: "Your booking: destructive text button that cancels the booking")
                        .font(.matchaTitleSmall)
                        .foregroundStyle(.v2Error)
                        .frame(maxWidth: .infinity, minHeight: 48)
                }
                .buttonStyle(.plain)
                .disabled(viewModel.isCancelling)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 12)
        }
        .navigationTitle(Text("Your booking", comment: "Your booking: screen title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Your booking", comment: "Your booking: screen title")
                    .font(.matchaTitleSmall)
                    .foregroundStyle(.v2Text)
            }
        }
        .sheet(isPresented: $isRescheduling) {
            BookTableSheet(restaurant: restaurant, rescheduling: booking) { updated in
                booking = updated
                isRescheduling = false
            }
        }
    }

    private struct DetailRow<Content: View>: View {
        let symbol: String
        let tint: Color
        let tile: Color
        @ViewBuilder let content: Content

        @ScaledMetric(relativeTo: .body) private var tileSize = 40.0

        var body: some View {
            HStack(spacing: 16) {
                Image(systemName: symbol)
                    .foregroundStyle(tile)
                    .frame(width: tileSize, height: tileSize)
                    .background(tint, in: .rect(cornerRadius: 12))
                    .accessibilityHidden(true)
                content
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func cancel() {
        Task {
            if await viewModel.cancel(booking) {
                onCancelled()
            }
        }
    }
}

#Preview {
    @Previewable @State var booking = SampleData.upcomingBooking
    NavigationStack {
        ManageBookingView(booking: $booking, restaurant: SampleData.restaurants[0]) {}
    }
}

#Preview("Dark") {
    @Previewable @State var booking = SampleData.upcomingBooking
    NavigationStack {
        ManageBookingView(booking: $booking, restaurant: SampleData.restaurants[0]) {}
    }
    .preferredColorScheme(.dark)
}
