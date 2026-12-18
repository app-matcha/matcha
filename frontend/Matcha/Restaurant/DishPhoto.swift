//
//  DishPhoto.swift
//  Matcha
//

import SwiftUI

struct DishPhoto: View {
    let dish: Dish
    var size = PhotoSize.large

    var body: some View {
        if let photo = dish.photo {
            // NOTE: decorative, like a RemotePhoto: the caller labels the photo or hides it.
            Image(photo)
                .resizable()
                .scaledToFill()
                .accessibilityHidden(true)
        } else if let url = dish.photoURL {
            RemotePhoto(url: url, size: size)
        }
    }
}
