//
//  RestaurantHeader.swift
//  Matcha
//

import SwiftUI

/// The top of a restaurant's page: its name, meta line, neighbourhood and opening hours.
struct RestaurantHeader: View {
    let restaurant: Restaurant

    var body: some View {
        VStack(alignment: .leading, spacing: .space300) {
            Text(verbatim: restaurant.name)
                .font(.matchaTitle)
                .foregroundStyle(.v2Text)
                .lineLimit(2)
                .accessibilityAddTraits(.isHeader)

            if restaurant.rating != nil || restaurant.priceRange != nil || restaurant.priceLevel > 0
                || !restaurant.cuisineTags.isEmpty
            {
                RestaurantMetaLine(restaurant: restaurant)
            }

            if !restaurant.neighbourhood.isEmpty {
                HStack(spacing: .space300) {
                    Image(systemName: "mappin.circle.fill")
                        .foregroundStyle(.v2Sky)
                        .accessibilityHidden(true)
                    Text(verbatim: restaurant.neighbourhood)
                        .foregroundStyle(.v2Text)
                }
                .font(.matchaBodyStrong)
            }

            if let status = OpeningStatus(hours: restaurant.hours, at: .now) {
                OpeningHoursRow(hours: restaurant.hours, status: status)
            }
        }
    }
}
