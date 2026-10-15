//
//  BookTableViewModelTests.swift
//  MatchaTests
//

import Foundation
import Testing
@testable import Matcha

@MainActor
struct BookTableViewModelTests {
    private let tonight = DateComponents(hour: 20, minute: 30)

    private func makeViewModel(_ scenario: SampleScenario = .normal) throws -> BookTableViewModel {
        let service = RestaurantService(scenario: .normal, delay: .zero)
        let restaurant = try #require(service.restaurant(id: "forno-da-graca"))
        return BookTableViewModel(restaurant: restaurant, service: BookingService(scenario: scenario, delay: .zero))
    }

    @Test func defaultsToTwoPeopleToday() throws {
        let viewModel = try makeViewModel()
        #expect(viewModel.people == 2)
        #expect(viewModel.days.count == 3)
        #expect(viewModel.selectedDay == viewModel.days.first)
        #expect(Calendar.current.isDateInToday(viewModel.selectedDay.id))
    }

    @Test func selects2030WhenAvailable() async throws {
        let viewModel = try makeViewModel()
        await viewModel.loadSlots()
        #expect(viewModel.selectedSlot?.id == tonight)
        #expect(viewModel.canReserve)
    }

    @Test func primaryTitleNamesTimeAndPeople() async throws {
        let viewModel = try makeViewModel()
        await viewModel.loadSlots()
        let slot = try #require(viewModel.selectedSlot)
        let time = slot.date(on: viewModel.selectedDay.id).formatted(.dateTime.hour().minute())
        #expect(String(localized: viewModel.primaryTitle) == "Book \(time) · 2 people")
    }

    @Test func fullyBookedTodayDisablesReserveAndAsksForAnotherTime() async throws {
        let viewModel = try makeViewModel(.fullyBooked)
        await viewModel.loadSlots()
        #expect(viewModel.isFullyBooked)
        #expect(!viewModel.canReserve)
        #expect(String(localized: viewModel.primaryTitle) == "Pick another time")
    }

    @Test func changingDayReloadsSlots() async throws {
        let viewModel = try makeViewModel(.fullyBooked)
        await viewModel.loadSlots()
        viewModel.selectedDay = viewModel.days[1]
        await viewModel.loadSlots()
        #expect(!viewModel.isFullyBooked)
        #expect(viewModel.selectedSlot?.id == tonight)
        #expect(viewModel.canReserve)
    }

    @Test func reserveReturnsBooking() async throws {
        let viewModel = try makeViewModel()
        await viewModel.loadSlots()
        let booking = try await viewModel.reserve()
        #expect(booking.restaurantID == "forno-da-graca")
        #expect(booking.people == 2)
        #expect(Calendar.current.dateComponents([.hour, .minute], from: booking.date) == tonight)
        #expect(Calendar.current.isDateInToday(booking.date))
    }
}
