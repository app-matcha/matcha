//
//  ListProgress.swift
//  Matcha
//

import Foundation

/// How far the user is through a list, from their confirmed visits.
nonisolated struct ListProgress: Identifiable, Sendable {
    let list: PlaceList
    let visits: [Restaurant.ID: Date]

    var id: PlaceList.ID { list.id }

    var total: Int { list.places.count }

    var visitedCount: Int {
        list.places.count(where: isVisited)
    }

    var isComplete: Bool { total > 0 && visitedCount == total }

    var remaining: [ListPlace] {
        list.places.filter { !isVisited($0) }
    }

    /// The day the last place was visited, once every place is.
    var earnedAt: Date? {
        guard isComplete else { return nil }
        return list.places.compactMap { visits[$0.restaurantID] }.max()
    }

    func isVisited(_ place: ListPlace) -> Bool {
        visits[place.restaurantID] != nil
    }

    /// Whole days until the list ends, or nil when it has no end.
    func daysLeft(from now: Date = .now, calendar: Calendar = .current) -> Int? {
        guard let endsAt = list.endsAt else { return nil }
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: endsAt).day ?? 0
        return max(days, 0)
    }
}
