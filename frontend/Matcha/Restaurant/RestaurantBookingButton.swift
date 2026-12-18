//
//  RestaurantBookingButton.swift
//  Matcha
//

import SwiftUI

struct RestaurantBookingButton: View {
    let restaurant: Restaurant
    let openDrawer: () -> Void

    @Environment(\.openURL) private var openURL

    var body: some View {
        Group {
            switch restaurant.bookingOption {
            case .online:
                Button(action: openDrawer) {
                    Text("Book a table", comment: "Restaurant detail: opens the booking drawer")
                }
            case .call:
                Button(action: openDrawer) {
                    Text(
                        "Call to book",
                        comment: "Restaurant detail: opens the booking drawer of a place that books by phone"
                    )
                }
            case .walkIn:
                if let url = restaurant.directionsURL {
                    Button {
                        openURL(url)
                    } label: {
                        Label {
                            Text(
                                "Get directions",
                                comment: "Restaurant detail: opens directions to a place that takes no bookings"
                            )
                        } icon: {
                            Image(systemName: "location.fill")
                        }
                    }
                }
            }
        }
        .buttonStyle(.matchaPrimary)
    }
}
