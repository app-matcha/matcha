//
//  FeaturedRestaurantCard.swift
//  Matcha
//

import SwiftUI

struct FeaturedRestaurantCard: View {
    let restaurant: Restaurant
    /// Space above the content when the card runs under the status and navigation bars.
    var topInset: CGFloat = 0
    /// The photo's size, fixed to the screen so it never rescales while the card is dragged. Nil fills the card.
    var photoSize: CGSize?
    var photoIndex = 0

    @Environment(\.redactionReasons) private var redactionReasons

    var body: some View {
        let price = String(repeating: "€", count: restaurant.priceLevel)
        VStack(alignment: .leading, spacing: 12) {
            PhotoPager(current: photoIndex, count: restaurant.photoCount)

            Spacer(minLength: 0)

            if restaurant.isTopRated {
                GlassPill(isGlass: false) {
                    Label {
                        Text("Top rated", comment: "Home card: badge on a top-rated place")
                    } icon: {
                        Image(systemName: "trophy.fill")
                            .foregroundStyle(.v2Butter)
                    }
                    .font(.matchaLabelSmall)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(verbatim: restaurant.name)
                    .font(.matchaTitle)
                    .lineLimit(2)
                Text(verbatim: "\(String(localized: restaurant.cuisine)) · \(price)")
                    .font(.matchaLabel)
                    .opacity(0.9)
            }
            .foregroundStyle(.v2On)

            FlowLayout {
                if let rating = restaurant.rating {
                    GlassPill(isGlass: false) { MetaLabel(.rating(rating, reviews: nil)) }
                }
                if let distance = restaurant.distance {
                    GlassPill(isGlass: false) { MetaLabel(.distance(distance)) }
                }
                if restaurant.closesAt != nil {
                    GlassPill(isGlass: false) { MetaLabel(.openNow) }
                }
            }

            if let highlight = restaurant.highlight {
                Label {
                    Text(highlight)
                        .foregroundStyle(.v2On)
                } icon: {
                    Image(systemName: "heart.fill")
                        .foregroundStyle(.v2Primary)
                }
                .font(.matchaLabel)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, topInset)
        .padding(.bottom, 16)
        // NOTE: The card is a fixed-height photo, so its overlay text stops at xxxLarge rather than clipping; the
        // restaurant detail opened from the card scales fully.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(alignment: .top) {
            Color.black
                .overlay {
                    if !redactionReasons.isEmpty {
                        LinearGradient(
                            colors: [Color(white: 0.24), Color(white: 0.13)],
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
                            .init(color: .black.opacity(0.8), location: 1)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
                .frame(width: photoSize?.width, height: photoSize?.height)
                .clipped()
                // NOTE: placeholder redaction turns solid fills light grey; the skeleton keeps its dark backdrop.
                .unredacted()
        }
    }

    private struct PhotoPager: View {
        let current: Int
        let count: Int

        var body: some View {
            HStack(spacing: 4) {
                ForEach(0..<count, id: \.self) { index in
                    Capsule()
                        .fill(.white.opacity(index == current ? 1 : 0.35))
                        .frame(height: 4)
                }
                Text(
                    "\(current + 1) / \(count)",
                    comment: "Home card: photo pager position, current photo of the total"
                )
                    .font(.matchaCaption)
                    .foregroundStyle(.v2On)
                    .fixedSize()
                    .padding(.leading, 8)
            }
            .accessibilityHidden(true)
        }
    }
}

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
