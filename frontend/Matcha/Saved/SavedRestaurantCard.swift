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

    var body: some View {
        VStack(alignment: .leading) {
            Color.v2Subtle
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    if let photo = restaurant.photos.first, redactionReasons.isEmpty {
                        Image(photo)
                            .resizable()
                            .scaledToFill()
                    }
                }
                .clipShape(.rect(cornerRadius: 20))
                // NOTE: clipping only trims the drawing; without this the filled photo's taps reach the chips above.
                .contentShape(.rect(cornerRadius: 20))
                .accessibilityHidden(true)

            Text(verbatim: restaurant.name)
                .font(.matchaTitleSmall)
                .foregroundStyle(.v2Text)

            HStack {
                Circle()
                    .fill(.v2Matcha)
                    .frame(width: dotSize, height: dotSize)
                    .accessibilityHidden(true)
                Text(
                    "\(restaurant.tasteFit)% · \(restaurant.distance, format: distanceStyle)",
                    comment: "Saved grid card: taste match percent, then distance, e.g. 93% · 0.6 km"
                )
                    .font(.matchaLabelSmall)
                    .foregroundStyle(.v2Text2)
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
