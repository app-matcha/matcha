//
//  BookTableSheet.swift
//  Matcha
//

import SwiftUI

struct BookTableSheet: View {
    let restaurant: Restaurant

    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    if restaurant.bookingURL != nil {
                        Text(
                            "\(restaurant.name) takes bookings on TheFork.",
                            comment: "Book a table: lede; the value is the restaurant name"
                        )
                        .font(.matchaBodyStrong)
                        .foregroundStyle(.v2Text)
                        Text(
                            "We’ll open it so you can pick a time. Check in here after your meal for +30 leaves.",
                            comment: "Book a table: explains the link out to TheFork"
                        )
                        .font(.matchaBody)
                        .foregroundStyle(.v2Text2)
                    } else {
                        Text(
                            """
                            \(restaurant.name) doesn’t take online bookings. \
                            Open it in Google Maps to call or get there.
                            """,
                            comment: "Book a table: lede when the place has no booking site; the value is its name"
                        )
                        .font(.matchaBody)
                        .foregroundStyle(.v2Text2)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
            }
            .scrollBounceBehavior(.basedOnSize)
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 12) {
                    if let bookingURL = restaurant.bookingURL {
                        Button {
                            open(bookingURL)
                        } label: {
                            Text("Book on TheFork", comment: "Book a table: opens the restaurant on TheFork")
                        }
                        .buttonStyle(.matchaPrimary)
                    }
                    if let mapsURL = restaurant.mapsURL {
                        Button {
                            open(mapsURL)
                        } label: {
                            Text("Open in Google Maps", comment: "Book a table: opens the restaurant in Google Maps")
                        }
                        .buttonStyle(.matchaSecondary)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
            }
            .navigationTitle(Text("Book a table", comment: "Book a table: sheet title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Button(role: .close) { dismiss() }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func open(_ url: URL) {
        openURL(url)
        dismiss()
    }
}

#Preview {
    Text(verbatim: "Detail")
        .sheet(isPresented: .constant(true)) {
            BookTableSheet(restaurant: SampleData.restaurants[0])
        }
}

#Preview("No booking site") {
    Text(verbatim: "Detail")
        .sheet(isPresented: .constant(true)) {
            BookTableSheet(restaurant: SampleData.restaurants[1])
        }
        .preferredColorScheme(.dark)
}
