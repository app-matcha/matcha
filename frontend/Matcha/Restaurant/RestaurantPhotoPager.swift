//
//  RestaurantPhotoPager.swift
//  Matcha
//

import SwiftUI

struct RestaurantPhotoPager: View {
    let restaurant: Restaurant
    let onOpen: (Int) -> Void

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
                .disabled(restaurant.photoCount == 0)
                .accessibilityLabel(Text("Photos", comment: "Restaurant detail: VoiceOver label of the top photo"))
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
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.black.opacity(0.5), in: .capsule)
                }
                .padding(.bottom, 12)
            }
        }
        .onAppear { PhotoLoader.shared.prefetch(restaurant.photoURLs) }
    }
}
