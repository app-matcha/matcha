//
//  RestaurantPhoto.swift
//  Matcha
//

import SwiftUI

struct RestaurantPhoto: View {
    let restaurant: Restaurant
    var index = 0
    var size = PhotoSize.large

    var body: some View {
        if let photo = restaurant.photos.dropFirst(index).first ?? restaurant.photos.first {
            // NOTE: decorative, like a RemotePhoto: the caller labels the photo or hides it.
            Image(photo)
                .resizable()
                .scaledToFill()
                .accessibilityHidden(true)
        } else if let url = restaurant.photoURLs.dropFirst(index).first ?? restaurant.photoURLs.first {
            RemotePhoto(url: url, size: size)
        }
    }
}
