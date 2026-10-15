//
//  BookingService.swift
//  Matcha
//

import EventKit
import Foundation

final class BookingService {
    private static let tonight = DateComponents(hour: 20, minute: 30)
    private static let times = [
        DateComponents(hour: 19, minute: 30),
        DateComponents(hour: 20, minute: 0),
        tonight,
        DateComponents(hour: 21, minute: 0)
    ]

    private let scenario: SampleScenario
    private let delay: Duration

    init(scenario: SampleScenario = .current, delay: Duration = .milliseconds(400)) {
        self.scenario = scenario
        self.delay = delay
    }

    func nextAvailableSlot(restaurantID: Restaurant.ID) -> TimeSlot? {
        scenario == .fullyBooked ? nil : TimeSlot(id: Self.tonight, isAvailable: true)
    }

    func availability(restaurantID: Restaurant.ID, day: BookingDay) async throws -> [TimeSlot] {
        try await Task.sleep(for: delay)
        let isFull = scenario == .fullyBooked && Calendar.current.isDateInToday(day.id)
        return Self.times.map { TimeSlot(id: $0, isAvailable: !isFull) }
    }

    func book(restaurantID: Restaurant.ID, day: BookingDay, slot: TimeSlot, people: Int) async throws -> Booking {
        try await Task.sleep(for: delay)
        guard slot.isAvailable else { throw SampleError.unavailable }
        return Booking(id: UUID(), restaurantID: restaurantID, date: slot.date(on: day.id), people: people)
    }

    func reschedule(_ booking: Booking, day: BookingDay, slot: TimeSlot, people: Int) async throws -> Booking {
        try await Task.sleep(for: delay)
        guard slot.isAvailable else { throw SampleError.unavailable }
        var updated = booking
        updated.date = slot.date(on: day.id)
        updated.people = people
        return updated
    }

    func cancel(_ booking: Booking) async throws {
        try await Task.sleep(for: delay)
    }

    func addToCalendar(_ booking: Booking, restaurant: Restaurant) async throws {
        let store = EKEventStore()
        guard try await store.requestWriteOnlyAccessToEvents() else { throw SampleError.unavailable }
        let event = EKEvent(eventStore: store)
        event.title = restaurant.name
        event.location = restaurant.address
        event.startDate = booking.date
        event.endDate = booking.date.addingTimeInterval(90 * 60)
        event.calendar = store.defaultCalendarForNewEvents
        try store.save(event, span: .thisEvent)
    }
}
