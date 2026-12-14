//
//  CheckInView.swift
//  Matcha
//

import SwiftUI

struct CheckInView: View {
    let restaurantID: Restaurant.ID
    let onCheckedIn: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var isCheckingIn = false
    @ScaledMetric(relativeTo: .largeTitle) private var illustrationHeight = 200.0

    private let restaurant: Restaurant?
    private let visits = VisitService()

    init(restaurantID: Restaurant.ID, onCheckedIn: @escaping () -> Void) {
        self.restaurantID = restaurantID
        self.onCheckedIn = onCheckedIn
        restaurant = RestaurantService().restaurant(id: restaurantID)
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
                .padding(.horizontal, .screenMargin)
                .padding(.vertical, 24)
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
            .padding(.horizontal, .screenMargin)
            .padding(.bottom, 12)
            .background(.v2Bg)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.hidden, for: .tabBar)
    }

    private var summary: Text {
        Text(
            "Today · \(Date.now, format: .dateTime.hour().minute())",
            comment: "Check in: when the visit is; the value is the current time"
        )
    }

    private func checkIn() {
        isCheckingIn = true
        Task {
            defer { isCheckingIn = false }
            guard (try? await visits.checkIn(restaurantID)) != nil else { return }
            onCheckedIn()
        }
    }
}

#Preview("Light") {
    NavigationStack {
        CheckInView(restaurantID: "forno-da-graca") {}
    }
}

#Preview("Dark") {
    NavigationStack {
        CheckInView(restaurantID: "forno-da-graca") {}
    }
    .preferredColorScheme(.dark)
}
