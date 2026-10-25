//
//  BookedView.swift
//  Matcha
//

import SwiftUI

struct BookedView: View {
    let restaurant: Restaurant
    let onDone: () -> Void

    @State private var booking: Booking
    @State private var hasAppeared = false
    @State private var isAddedToCalendar = false
    @State private var calendarFailed = false

    private let service = BookingService()

    init(booking: Booking, restaurant: Restaurant, onDone: @escaping () -> Void) {
        self.restaurant = restaurant
        self.onDone = onDone
        _booking = State(initialValue: booking)
    }

    var body: some View {
        let day = BookingDay(id: Calendar.current.startOfDay(for: booking.date))
        let people = Text("\(booking.people) people", comment: "Booked: party size in the booking summary")
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    Image(.spotBooked)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 200)
                        .accessibilityHidden(true)

                    VStack(spacing: 8) {
                        Text("Table booked!", comment: "Booked: title after a table is booked")
                            .font(.matchaTitle)
                            .foregroundStyle(.v2Text)
                        Text(
                            "Enjoy the \(Text(restaurant.craving))! We’ll remind you an hour before.",
                            comment: "Booked: message; the value is the food craved, such as pizza"
                        )
                        .font(.matchaBody)
                        .foregroundStyle(.v2Text2)
                    }
                    .multilineTextAlignment(.center)

                    NavigationLink(value: booking) {
                        RestaurantCard(
                            restaurant: restaurant,
                            subtitle: Text(
                                "\(Text(day.title)) · \(booking.date, format: .dateTime.hour().minute()) · \(people)",
                                comment: "Booked: booking summary; the values are the day, the time and the party size"
                            )
                        )
                    }
                    .buttonStyle(.plain)

                    EarnLeavesNote(leaves: 30)
                }
                .padding(24)
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 12) {
                    if calendarFailed {
                        InlineNotice(
                            systemImage: "calendar.badge.exclamationmark",
                            message: LocalizedStringResource(
                                "Couldn’t add this booking to your calendar. Check Calendar access in Settings.",
                                comment: "Booked: notice when adding the booking to the calendar fails or is denied"
                            )
                        )
                    }

                    Button(action: addToCalendar) {
                        if isAddedToCalendar {
                            Text(
                                "Added to calendar",
                                comment: "Booked: primary button label once the booking is in the calendar"
                            )
                        } else {
                            Text(
                                "Add to calendar",
                                comment: "Booked: primary button that adds the booking to the calendar"
                            )
                        }
                    }
                    .buttonStyle(.matchaPrimary)
                    .disabled(isAddedToCalendar)

                    Button(action: onDone) {
                        Text("Done", comment: "Booked: secondary button that closes the confirmation")
                    }
                    .buttonStyle(.matchaSecondary)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
            }
            .navigationDestination(for: Booking.self) { _ in
                ManageBookingView(booking: $booking, restaurant: restaurant, onCancelled: onDone)
            }
        }
        .onAppear { hasAppeared = true }
        .sensoryFeedback(.success, trigger: hasAppeared)
    }

    private func addToCalendar() {
        Task {
            do {
                try await service.addToCalendar(booking, restaurant: restaurant)
                isAddedToCalendar = true
                calendarFailed = false
            } catch {
                calendarFailed = true
            }
        }
    }
}

#Preview {
    BookedView(booking: SampleData.upcomingBooking, restaurant: SampleData.restaurants[0]) {}
}

#Preview("Dark") {
    BookedView(booking: SampleData.upcomingBooking, restaurant: SampleData.restaurants[0]) {}
        .preferredColorScheme(.dark)
}
