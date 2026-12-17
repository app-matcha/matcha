//
//  PlaceList.swift
//  Matcha
//

import DeveloperToolsSupport
import Foundation

/// A curated list on Explore. Its text is content from the dataset, so it is shown as written, not localized.
nonisolated struct PlaceList: Identifiable, Sendable {
    enum Kind: Sendable {
        /// Big numbers, and a badge for visiting every place before `endsAt`.
        case ranked
        /// A tag per place, such as "Date night".
        case tagged
    }

    let id: String
    let title: String
    let kind: Kind
    let lede: String
    let closing: String
    let cover: ImageResource
    let badge: ListBadge
    let endsAt: Date?
    let places: [ListPlace]
}
