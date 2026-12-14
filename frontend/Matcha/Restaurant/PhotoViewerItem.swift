//
//  PhotoViewerItem.swift
//  Matcha
//

import Foundation

enum PhotoViewerItem: Identifiable, Hashable {
    case photos(Int)
    case dish(Dish.ID)

    var id: Self { self }
}
