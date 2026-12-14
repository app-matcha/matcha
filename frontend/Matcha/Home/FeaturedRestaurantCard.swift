//
//  FeaturedRestaurantCard.swift
//  Matcha
//

import SwiftUI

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

            VStack(alignment: .leading, spacing: 8) {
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
                    GlassPill(isGlass: false) {
                        Text(verbatim: String(repeating: "€", count: restaurant.priceLevel))
                            .font(.matchaLabel)
                    }
                    if let distance = restaurant.cardDistance {
                        GlassPill(isGlass: false) { MetaLabel(.distance(distance)) }
                    }
                    if let rating = restaurant.rating {
                        GlassPill(isGlass: false) { MetaLabel(.rating(rating, reviews: nil)) }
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
        }
        .padding(.horizontal, .screenMargin)
        .padding(.top, insets.top + 8)
        .padding(.bottom, insets.bottom + 16)
        // NOTE: The card is a fixed-height photo, so its overlay text stops at xxxLarge rather than clipping; the
        // restaurant detail opened from the card scales fully.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background {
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
            HStack(spacing: 4) {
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
