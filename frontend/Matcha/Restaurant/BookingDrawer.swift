//
//  BookingDrawer.swift
//  Matcha
//

import SwiftUI

struct BookingDrawer: View {
    let restaurant: Restaurant

    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var height = 280.0
    @State private var isCallUnavailable = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    switch restaurant.bookingOption {
                    case .online(let provider, let url):
                        Button {
                            open(url)
                        } label: {
                            if provider.contains(".") {
                                Text(
                                    "Book on their website",
                                    comment: "Booking drawer: opens the restaurant's own booking page"
                                )
                            } else {
                                Text(
                                    "Book on \(provider)",
                                    comment: """
                                        Booking drawer: opens the booking site; the value is its name, e.g. TheFork
                                        """
                                )
                            }
                        }
                        .buttonStyle(.matchaPrimary)
                        DirectionsButton(restaurant: restaurant, open: open)
                    case .call(let url):
                        Button {
                            open(url)
                        } label: {
                            Label {
                                Text("Call to book", comment: "Booking drawer: calls the restaurant to book a table")
                            } icon: {
                                Image(systemName: "phone.fill")
                            }
                        }
                        .buttonStyle(.matchaPrimary)
                        DirectionsButton(restaurant: restaurant, open: open)
                    case .walkIn:
                        if let url = restaurant.directionsURL {
                            Button {
                                open(url)
                            } label: {
                                Label {
                                    Text(
                                        "Get directions",
                                        comment: "Booking drawer: opens directions when the place takes no bookings"
                                    )
                                } icon: {
                                    Image(systemName: "location.fill")
                                }
                            }
                            .buttonStyle(.matchaPrimary)
                        }
                    }
                }
                .padding(.horizontal, .screenMargin)
                .padding(.vertical)
            }
            .scrollBounceBehavior(.basedOnSize)
            .onScrollGeometryChange(for: Double.self) { geometry in
                geometry.contentSize.height + geometry.contentInsets.top + geometry.contentInsets.bottom
            } action: { _, newHeight in
                height = newHeight
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .tint(.v2Text)
                }
            }
        }
        .presentationDetents([.height(height)])
        .presentationDragIndicator(.visible)
        .callUnavailableAlert(phone: restaurant.phone, isPresented: $isCallUnavailable)
    }

    private func open(_ url: URL) {
        openURL(url) { accepted in
            if accepted {
                dismiss()
            } else {
                isCallUnavailable = url.scheme == "tel"
            }
        }
    }

    private var title: Text {
        switch restaurant.bookingOption {
        case .online:
            Text("Grab a table", comment: "Booking drawer: title when the place books online")
        case .call:
            Text("Book by phone", comment: "Booking drawer: title when the place only books by phone")
        case .walkIn:
            Text("Just walk in", comment: "Booking drawer: title when the place takes no bookings")
        }
    }

    private struct DirectionsButton: View {
        let restaurant: Restaurant
        let open: (URL) -> Void

        var body: some View {
            if let url = restaurant.directionsURL {
                Button {
                    open(url)
                } label: {
                    Text("Directions", comment: "Booking drawer: opens directions to the restaurant")
                }
                .buttonStyle(.matchaSecondary)
            }
        }
    }
}

#Preview("Online") {
    Color.clear
        .sheet(isPresented: .constant(true)) {
            BookingDrawer(restaurant: SampleData.restaurants[0])
        }
}

#Preview("Call") {
    Color.clear
        .sheet(isPresented: .constant(true)) {
            BookingDrawer(restaurant: SampleData.restaurants[1])
        }
        .preferredColorScheme(.dark)
}
