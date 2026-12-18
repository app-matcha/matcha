//
//  DishPhoto.swift
//  Matcha
//

import SwiftUI

struct DishPhoto: View {
    let dish: Dish

    var body: some View {
        if let photo = dish.photo {
            // swiftlint:disable:next accessibility_label_for_image - the caller labels or hides the photo
            Image(photo)
                .resizable()
                .scaledToFill()
        } else if let url = dish.photoURL {
            RemotePhoto(url: url)
        }
    }
}
