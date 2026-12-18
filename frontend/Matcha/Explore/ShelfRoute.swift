//
//  ShelfRoute.swift
//  Matcha
//

import Foundation

/// One of Explore's shelves, opened as a page with See all.
nonisolated enum ShelfRoute: Hashable, CaseIterable {
    case hot
    case new

    var title: LocalizedStringResource {
        switch self {
        case .hot: LocalizedStringResource("Hot right now", comment: "Explore: title of the hot shelf and of its page")
        case .new: LocalizedStringResource("New in Lisbon", comment: "Explore: title of the new shelf and of its page")
        }
    }
}
