//
//  RestaurantPhoto.swift
//  Matcha
//

import SwiftUI

struct RestaurantPhoto: View {
    let restaurant: Restaurant

    var body: some View {
        if let photo = restaurant.photos.first {
            Image(photo)
                .resizable()
                .scaledToFill()
        } else if let url = restaurant.photoURLs.first {
            AsyncImage(url: url) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                Color.v2Subtle
            }
        }
    }
}
