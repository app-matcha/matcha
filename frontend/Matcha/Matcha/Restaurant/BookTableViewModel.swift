//
//  BookTableViewModel.swift
//  Matcha
//

import Foundation

@MainActor
@Observable
final class BookTableViewModel {
    private static let preferredTime = DateComponents(hour: 20, minute: 30)

    let restaurant: Restaurant
    let days: [BookingDay]
    var people = 2
    var selectedDay: BookingDay
    private(set) var slots: [TimeSlot] = []
    var selectedSlot: TimeSlot?
    private(set) var isReserving = false

    private let rescheduling: Booking?
    private let service: BookingService

    init(restaurant: Restaurant, rescheduling: Booking? = nil, service: BookingService = .init(), now: Date = .now) {
        let today = Calendar.current.startOfDay(for: now)
        let days = (0..<3)
            .compactMap { Calendar.current.date(byAdding: .day, value: $0, to: today) }
            .map(BookingDay.init)
        self.restaurant = restaurant
        self.rescheduling = rescheduling
        self.service = service
        self.days = days
        selectedDay = BookingDay(id: today)
        if let rescheduling {
            people = rescheduling.people
            let bookedDay = BookingDay(id: Calendar.current.startOfDay(for: rescheduling.date))
            if days.contains(bookedDay) {
                selectedDay = bookedDay
            }
        }
    }

    var isFullyBooked: Bool {
        !slots.isEmpty && !slots.contains(where: \.isAvailable)
    }

    var canReserve: Bool {
        selectedSlot?.isAvailable == true && !isReserving
    }

    var primaryTitle: LocalizedStringResource {
        guard let selectedSlot, selectedSlot.isAvailable else {
            return LocalizedStringResource(
                "Pick another time",
                comment: "Book a table: primary button when no time is free"
            )
        }
        let time = selectedSlot.date(on: selectedDay.id).formatted(.dateTime.hour().minute())
        return LocalizedStringResource(
            "Book \(time) · \(people) people",
            comment: "Book a table: primary button; the first value is the time, the second the party size"
        )
    }

    // NOTE: a failed load keeps the previous slots; no error state is designed for this sheet.
    func loadSlots() async {
        guard let loaded = try? await service.availability(restaurantID: restaurant.id, day: selectedDay) else {
            return
        }
        slots = loaded
        selectedSlot = loaded.first { $0.id == selectedSlot?.id && $0.isAvailable }
            ?? loaded.first { $0.id == Self.preferredTime && $0.isAvailable }
    }

    func reserve() async throws -> Booking {
        guard let selectedSlot else { throw SampleError.unavailable }
        isReserving = true
        defer { isReserving = false }
        if let rescheduling {
            return try await service.reschedule(rescheduling, day: selectedDay, slot: selectedSlot, people: people)
        }
        return try await service.book(restaurantID: restaurant.id, day: selectedDay, slot: selectedSlot, people: people)
    }
}
