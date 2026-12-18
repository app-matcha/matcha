//
//  RestaurantPhotoPager.swift
//  Matcha
//

import SwiftUI

struct RestaurantPhotoPager: View {
    let restaurant: Restaurant
    let transition: Namespace.ID
    let onOpen: (Int) -> Void

    @Environment(\.photoLoader) private var photoLoader
    @State private var selection = 0

    var body: some View {
        TabView(selection: $selection) {
            ForEach(0..<max(restaurant.photoCount, 1), id: \.self) { index in
                Button {
                    onOpen(index)
                } label: {
                    Color.v2Subtle
                        .overlay { RestaurantPhoto(restaurant: restaurant, index: index) }
                        .clipped()
                }
                .buttonStyle(.plain)
                .matchedTransitionSource(id: PhotoViewerItem.photos(index), in: transition)
                .disabled(restaurant.photoCount == 0)
                .accessibilityLabel(
                    Text(
                        "Photo \(index + 1) of \(restaurant.photoCount)",
                        comment: "Restaurant detail: VoiceOver label of a top photo, e.g. Photo 2 of 23"
                    )
                )
                .accessibilityHint(
                    Text(
                        "Opens full screen",
                        comment: "Restaurant detail: VoiceOver hint on a photo that opens the photo viewer"
                    )
                )
                .tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .frame(height: RestaurantDetailView.heroHeight)
        .overlay(alignment: .bottom) {
            if restaurant.photoCount > 1 {
                Button {
                    onOpen(selection)
                } label: {
                    Text(
                        "See all \(restaurant.photoCount) photos",
                        comment: "Restaurant detail: opens every photo full screen, e.g. See all 23 photos"
                    )
                    .font(.matchaBodyStrong)
                    .foregroundStyle(.v2Text)
                }
                .buttonStyle(.glass)
                .controlSize(.large)
                .padding(.bottom, .space300)
            }
        }
        .onAppear { photoLoader.prefetch(restaurant.photoURLs) }
    }
}
