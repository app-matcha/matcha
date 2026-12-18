//
//  ListProgressTests.swift
//  MatchaTests
//

import Foundation
import Testing

@testable import Matcha

@MainActor
struct ListProgressTests {
    private let list = SampleData.lists[0]

    @Test func countsOnlyThisListsVisits() {
        let progress = ListProgress(list: list, visits: ["zhanglala": .now, "not-on-the-list": .now])

        #expect(progress.visitedCount == 1)
        #expect(progress.total == list.places.count)
        #expect(progress.isComplete == false)
        #expect(progress.earnedAt == nil)
        #expect(progress.remaining.map(\.restaurantID) == list.places.dropFirst().map(\.restaurantID))
    }

    @Test func earnedOnTheLastVisit() {
        let start = Date(timeIntervalSince1970: 0)
        let visits = Dictionary(
            uniqueKeysWithValues: list.places.enumerated()
                .map { index, place in
                    (place.restaurantID, start.addingTimeInterval(Double(index) * 86_400))
                })
        let progress = ListProgress(list: list, visits: visits)

        #expect(progress.isComplete)
        #expect(progress.earnedAt == start.addingTimeInterval(Double(list.places.count - 1) * 86_400))
    }

    @Test func daysLeftUntilTheListEnds() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "UTC"))
        let now = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 15, hour: 18)))
        let end = try #require(calendar.date(from: DateComponents(year: 2027, month: 1, day: 1)))
        let ranked = PlaceList(
            id: list.id, title: list.title, kind: .ranked, lede: "", closing: "",
            cover: list.cover, badge: list.badge, endsAt: end, places: list.places
        )

        #expect(ListProgress(list: ranked, visits: [:]).daysLeft(from: now, calendar: calendar) == 17)
        #expect(ListProgress(list: SampleData.lists[2], visits: [:]).daysLeft(from: now, calendar: calendar) == nil)
    }
}
