//
//  RestaurantPhoto.swift
//  Matcha
//

import SwiftUI

struct RestaurantPhoto: View {
    let restaurant: Restaurant
    var index = 0

    var body: some View {
        if let photo = restaurant.photos.dropFirst(index).first ?? restaurant.photos.first {
            // swiftlint:disable:next accessibility_label_for_image - the caller labels or hides the photo
            Image(photo)
                .resizable()
                .scaledToFill()
        } else if let url = restaurant.photoURLs.dropFirst(index).first ?? restaurant.photoURLs.first {
            RemotePhoto(url: url)
        }
    }
}
