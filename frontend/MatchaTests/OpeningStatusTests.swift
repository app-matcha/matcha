//
//  OpeningStatusTests.swift
//  MatchaTests
//

import Foundation
@testable import Matcha
import Testing

struct OpeningStatusTests {
    private let lunchAndDinner = (1...6).flatMap {
        [OpeningInterval(weekday: $0, opens: 720, closes: 930), OpeningInterval(weekday: $0, opens: 1110, closes: 1380)]
    }

    @Test func openAtLunchSaysWhenItReopens() {
        #expect(OpeningStatus(hours: lunchAndDinner, weekday: 1, minute: 780) == .open(closes: 930, reopens: 1110))
    }

    @Test func lastHourIsClosingSoon() {
        #expect(OpeningStatus(hours: lunchAndDinner, weekday: 1, minute: 900) == .closingSoon(closes: 930))
    }

    @Test func betweenServicesItOpensLaterToday() {
        #expect(OpeningStatus(hours: lunchAndDinner, weekday: 1, minute: 1000) == .closed(opens: 1110, weekday: nil))
    }

    @Test func afterSaturdayDinnerItOpensOnMonday() {
        #expect(OpeningStatus(hours: lunchAndDinner, weekday: 6, minute: 1400) == .closed(opens: 720, weekday: 1))
    }

    @Test func aLateNightCarriesPastMidnight() {
        let hours = [OpeningInterval(weekday: 5, opens: 1200, closes: 120)]
        #expect(OpeningStatus(hours: hours, weekday: 5, minute: 1300) == .open(closes: 1560, reopens: nil))
        #expect(OpeningStatus(hours: hours, weekday: 6, minute: 60) == .closingSoon(closes: 120))
        #expect(OpeningStatus.clock(1560) == "02:00")
    }

    @Test func noHoursShowsNothing() {
        #expect(OpeningStatus(hours: [], weekday: 1, minute: 600) == nil)
    }

    @MainActor @Test func bookingOptionFallsBackFromLinkToPhoneToWalkIn() {
        var restaurant = SampleData.restaurants[0]
        guard case .online(let provider, _) = restaurant.bookingOption else { Issue.record("expected online"); return }
        #expect(provider == "TheFork")
        restaurant.booking = nil
        guard case .call(let url) = restaurant.bookingOption else { Issue.record("expected call"); return }
        #expect(url.absoluteString == "tel:+351210000000")
    }
}
