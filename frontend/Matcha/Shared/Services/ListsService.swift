//
//  ListsService.swift
//  Matcha
//

import Foundation

// NOTE: reads SampleData until the lists endpoints and visit confirmation ("Did you go?") exist. With the
// backend on, Explore has no lists and nothing counts as visited.
final class ListsService {
    private let usesBackend: Bool

    init(usesBackend: Bool = Constants.usesBackend) {
        self.usesBackend = usesBackend
    }

    /// Explore order: the ranked list of the month first.
    func lists() -> [PlaceList] {
        usesBackend ? [] : SampleData.lists
    }

    /// Each confirmed visit's day, by restaurant.
    func visits(now: Date = .now, calendar: Calendar = .current) -> [Restaurant.ID: Date] {
        guard !usesBackend else { return [:] }
        return SampleData.visitDaysAgo.compactMapValues { calendar.date(byAdding: .day, value: -$0, to: now) }
    }

    func hotIDs() -> [Restaurant.ID] {
        usesBackend ? [] : SampleData.hotRestaurantIDs
    }

    func newIDs() -> [Restaurant.ID] {
        usesBackend ? [] : SampleData.newRestaurantIDs
    }
}
