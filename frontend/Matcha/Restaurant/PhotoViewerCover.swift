//
//  PhotoViewerCover.swift
//  Matcha
//

import SwiftUI

struct PhotoViewerCover: View {
    let restaurant: Restaurant
    let item: PhotoViewerItem

    var body: some View {
        switch item {
        case .photos(let index):
            PhotoViewer(count: restaurant.photoCount, startIndex: index) { index in
                RestaurantPhoto(restaurant: restaurant, index: index)
            }
        case .menu(let index):
            PhotoViewer(count: restaurant.menuPhotoURLs.count, startIndex: index, aspectRatio: 3 / 4) { index in
                RemotePhoto(url: restaurant.menuPhotoURLs[index])
            }
        case .dish(let id):
            let dishes = restaurant.dishes.filter { $0.photo != nil || $0.photoURL != nil }
            PhotoViewer(
                count: dishes.count,
                startIndex: dishes.firstIndex { $0.id == id } ?? 0,
                subtitle: Text(verbatim: restaurant.name),
                title: { Text(dishes[$0].name) },
                photo: { DishPhoto(dish: dishes[$0]) }
            )
        }
    }
}
