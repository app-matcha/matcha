//
//  SavedRestaurantCard.swift
//  Matcha
//

import SwiftUI

struct SavedRestaurantCard: View {
    let restaurant: Restaurant

    @Environment(\.redactionReasons) private var redactionReasons
    @ScaledMetric(relativeTo: .caption) private var dotSize = 8.0

    private let distanceStyle = Measurement<UnitLength>.FormatStyle.measurement(width: .abbreviated, usage: .asProvided)

    private var caption: String {
        [
            restaurant.tasteFit.map { (Double($0) / 100).formatted(.percent) },
            restaurant.distance?.formatted(distanceStyle)
        ]
        .compactMap(\.self)
        .joined(separator: " · ")
    }

    var body: some View {
        VStack(alignment: .leading) {
            Color.v2Subtle
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    if redactionReasons.isEmpty {
                        RestaurantPhoto(restaurant: restaurant)
                    }
                }
                .clipShape(.rect(cornerRadius: 20))
                // NOTE: clipping only trims the drawing; without this the filled photo's taps reach the chips above.
                .contentShape(.rect(cornerRadius: 20))
                .accessibilityHidden(true)

            Text(verbatim: restaurant.name)
                .font(.matchaTitleSmall)
                .foregroundStyle(.v2Text)

            if !caption.isEmpty {
                HStack {
                    Circle()
                        .fill(.v2Matcha)
                        .frame(width: dotSize, height: dotSize)
                        .accessibilityHidden(true)
                    Text(verbatim: caption)
                        .font(.matchaLabelSmall)
                        .foregroundStyle(.v2Text2)
                }
            }
        }
    }
}

#Preview {
    if let restaurant = SampleData.restaurants.first {
        SavedRestaurantCard(restaurant: restaurant)
            .padding()
    }
}
