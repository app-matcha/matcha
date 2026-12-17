//
//  ExploreFilter.swift
//  Matcha
//

import Foundation

/// Which places the Explore map shows.
nonisolated enum ExploreFilter: CaseIterable, Identifiable, Sendable {
    case all
    case hot
    case new
    case saved

    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .all: LocalizedStringResource("All", comment: "Explore: map filter chip that shows every place")
        case .hot: LocalizedStringResource("Hot", comment: "Explore: map filter chip for places that are hot right now")
        case .new: LocalizedStringResource("New", comment: "Explore: map filter chip for places new in the city")
        case .saved: LocalizedStringResource("Saved", comment: "Explore: map filter chip for the user's saved places")
        }
    }
}
