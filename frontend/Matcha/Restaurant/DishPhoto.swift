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
            Image(photo)
                .resizable()
                .scaledToFill()
        } else if let url = dish.photoURL {
            RemotePhoto(url: url, size: size)
        }
    }
}
