//
//  BookingServiceTests.swift
//  MatchaTests
//

import Foundation
import Testing
@testable import Matcha

@MainActor
struct BookingServiceTests {
    private let service = BookingService(scenario: .fullyBooked, delay: .zero)
    private let today = BookingDay(id: Calendar.current.startOfDay(for: .now))

    @Test func fullyBookedScenarioHasNoFreeSlotsToday() async throws {
        let slots = try await service.availability(restaurantID: "forno-da-graca", day: today)
        #expect(!slots.isEmpty)
        #expect(slots.allSatisfy { !$0.isAvailable })
    }

    @Test func tomorrowStillHasSlotsWhenFullyBooked() async throws {
        let tomorrow = try #require(Calendar.current.date(byAdding: .day, value: 1, to: today.id))
        let slots = try await service.availability(restaurantID: "forno-da-graca", day: BookingDay(id: tomorrow))
        #expect(slots.contains { $0.isAvailable })
    }

    @Test func cancelSucceeds() async throws {
        let booking = Booking(id: UUID(), restaurantID: "forno-da-graca", date: .now, people: 2)
        try await BookingService(scenario: .normal, delay: .zero).cancel(booking)
    }
}
