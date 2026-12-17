//
//  ListsService.swift
//  Matcha
//

import Foundation

// NOTE: reads SampleData even with the backend on: every list on the backend is still a draft, so
// GET /v1/lists returns nothing. Switch to the endpoints once lists are live and "Did you go?" exists.
final class ListsService {
    /// Explore order: the ranked list of the month first.
    func lists() -> [PlaceList] {
        SampleData.lists
    }

    /// Each confirmed visit's day, by restaurant.
    func visits(now: Date = .now, calendar: Calendar = .current) -> [Restaurant.ID: Date] {
        SampleData.visitDaysAgo.compactMapValues { calendar.date(byAdding: .day, value: -$0, to: now) }
    }

    func hotIDs() -> [Restaurant.ID] {
        SampleData.hotRestaurantIDs
    }

    func newIDs() -> [Restaurant.ID] {
        SampleData.newRestaurantIDs
    }
}
