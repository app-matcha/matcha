//
//  FeaturedRestaurantCard.swift
//  Matcha
//

import SwiftUI

/// The Home swipe card: photo, name, cuisine, price and whether it's open now.
struct FeaturedRestaurantCard: View {
    let restaurant: Restaurant
    var photoIndex = 0
    /// The bars over the full-screen card; the text stays clear of them while the photo runs underneath.
    var insets = EdgeInsets()

    @Environment(\.redactionReasons) private var redactionReasons

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PhotoPager(current: photoIndex, count: restaurant.photoCount)

            Spacer(minLength: 0)

            VStack(alignment: .leading, spacing: .space200) {
                Text(verbatim: restaurant.name)
                    .font(.matchaTitle)
                    .foregroundStyle(.v2On)
                    .lineLimit(2)

                FlowLayout {
                    if let cuisine = restaurant.cuisineTags.first {
                        GlassPill(isGlass: false) {
                            Label {
                                Text(verbatim: cuisine)
                            } icon: {
                                Image(systemName: "fork.knife")
                            }
                            .font(.matchaLabel)
                        }
                    }
                    if restaurant.priceLevel > 0 {
                        GlassPill(isGlass: false) {
                            Text(verbatim: String(repeating: "€", count: restaurant.priceLevel))
                                .font(.matchaLabel)
                        }
                    }
                    if restaurant.closesAt != nil {
                        GlassPill(isGlass: false) { MetaLabel(.openNow) }
                    }
                }
            }
        }
        .padding(.horizontal, .screenMargin)
        .padding(.top, insets.top + .space200)
        .padding(.bottom, insets.bottom + .space400)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background {
            Color.black
                .overlay {
                    if !redactionReasons.isEmpty {
                        LinearGradient(
                            colors: [.cardPlaceholderTop, .cardPlaceholderBottom],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    } else {
                        RestaurantPhoto(restaurant: restaurant, index: photoIndex)
                    }
                }
                .overlay {
                    LinearGradient(
                        stops: [
                            .init(color: .black.opacity(0.45), location: 0),
                            .init(color: .clear, location: 0.25),
                            .init(color: .clear, location: 0.45),
                            .init(color: .black.opacity(0.8), location: 1),
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
                // NOTE: placeholder redaction turns solid fills light grey; the skeleton keeps its dark backdrop.
                .unredacted()
        }
        .clipped()
        .contentShape(.rect)
    }

    /// Thin segments along the top edge, one per photo, like story pagers.
    private struct PhotoPager: View {
        let current: Int
        let count: Int

        var body: some View {
            HStack(spacing: .space100) {
                ForEach(0..<count, id: \.self) { index in
                    Capsule()
                        .fill(.white.opacity(index == current ? 1 : 0.4))
                        .frame(height: 4)
                }
            }
            .shadow(color: .black.opacity(0.25), radius: 2)
            .accessibilityHidden(true)
        }
    }
}

#if DEBUG
    #Preview("Light") {
        if let restaurant = SampleData.restaurants.first {
            FeaturedRestaurantCard(restaurant: restaurant)
        }
    }

    #Preview("Dark") {
        if let restaurant = SampleData.restaurants.first {
            FeaturedRestaurantCard(restaurant: restaurant)
                .preferredColorScheme(.dark)
        }
    }

    #Preview("Loading") {
        if let restaurant = SampleData.restaurants.first {
            FeaturedRestaurantCard(restaurant: restaurant)
                .redacted(reason: .placeholder)
        }
    }

    #Preview("AX3") {
        if let restaurant = SampleData.restaurants.first {
            FeaturedRestaurantCard(restaurant: restaurant)
                .dynamicTypeSize(.accessibility3)
        }
    }
#endif
