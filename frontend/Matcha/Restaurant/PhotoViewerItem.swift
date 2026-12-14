//
//  PhotoViewerItem.swift
//  Matcha
//

import Foundation

enum PhotoViewerItem: Identifiable, Hashable {
    case photos(Int)
    case dish(Dish.ID)
    case menu(Int)

    var id: Self { self }
}
