//
//  CheckInView.swift
//  Matcha
//

import SwiftUI

struct CheckInView: View {
    let booking: Booking
    let onCheckedIn: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var isCheckingIn = false
    @ScaledMetric(relativeTo: .largeTitle) private var illustrationHeight = 200.0

    private let restaurant: Restaurant?
    private let visits = VisitService()

    init(booking: Booking, onCheckedIn: @escaping () -> Void) {
        self.booking = booking
        self.onCheckedIn = onCheckedIn
        restaurant = RestaurantService().restaurant(id: booking.restaurantID)
    }

    var body: some View {
        ScrollView {
            if let restaurant {
                VStack(spacing: 24) {
                    Image(.spotCheckIn)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: illustrationHeight)
                        .accessibilityHidden(true)

                    VStack(spacing: 12) {
                        Text("You’re at \(restaurant.name)", comment: "Check in: title; the value is a restaurant name")
                            .font(.matchaTitle)
                            .foregroundStyle(.v2Text)
                            .accessibilityAddTraits(.isHeader)
                        Text(
                            "Check in to earn leaves and stamp \(restaurant.neighbourhood) in your passport.",
                            comment: "Check in: message; the value is the restaurant's neighbourhood"
                        )
                        .font(.matchaBody)
                        .foregroundStyle(.v2Text2)
                    }
                    .multilineTextAlignment(.center)

                    RestaurantCard(restaurant: restaurant, subtitle: summary)
                }
                .padding(24)
            }
        }
        .defaultScrollAnchor(.center, for: .alignment)
        .scrollBounceBehavior(.basedOnSize)
        .background(.v2Bg)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 12) {
                Button(action: checkIn) {
                    Text("Check in · +30 leaves", comment: "Check in: primary button; the leaves a check-in earns")
                }
                .buttonStyle(.matchaPrimary)
                .disabled(isCheckingIn || restaurant == nil)

                Button {
                    dismiss()
                } label: {
                    Text("Not now", comment: "Check in: secondary button that goes back without checking in")
                }
                .buttonStyle(.matchaSecondary)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 12)
            .background(.v2Bg)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.hidden, for: .tabBar)
    }

    private var summary: Text {
        let day = BookingDay(id: Calendar.current.startOfDay(for: booking.date))
        let people = Text("\(booking.people) people", comment: "Check in: party size in the booking summary")
        return Text(
            "\(Text(day.title)) · \(booking.date, format: .dateTime.hour().minute()) · \(people)",
            comment: "Check in: booking summary; the values are the day, the time and the party size"
        )
    }

    private func checkIn() {
        isCheckingIn = true
        Task {
            defer { isCheckingIn = false }
            guard (try? await visits.checkIn(booking)) != nil else { return }
            onCheckedIn()
        }
    }
}

#Preview("Light") {
    NavigationStack {
        CheckInView(booking: SampleData.upcomingBooking) {}
    }
}

#Preview("Dark") {
    NavigationStack {
        CheckInView(booking: SampleData.upcomingBooking) {}
    }
    .preferredColorScheme(.dark)
}
