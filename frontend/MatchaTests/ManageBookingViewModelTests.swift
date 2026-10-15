//
//  ManageBookingViewModelTests.swift
//  MatchaTests
//

import Foundation
import Testing
@testable import Matcha

@MainActor
struct ManageBookingViewModelTests {
    private let booking = Booking(id: UUID(), restaurantID: "forno-da-graca", date: .now, people: 2)

    @Test func cancelSucceeds() async {
        let viewModel = ManageBookingViewModel(service: BookingService(scenario: .normal, delay: .zero))
        let isCancelled = await viewModel.cancel(booking)
        #expect(isCancelled)
        #expect(!viewModel.cancelFailed)
        #expect(!viewModel.isCancelling)
    }

    @Test func cancelFailureIsExposed() async {
        let viewModel = ManageBookingViewModel(service: BookingService(scenario: .normal, delay: .seconds(10)))
        let booking = booking
        let task = Task { await viewModel.cancel(booking) }
        task.cancel()
        let isCancelled = await task.value
        #expect(!isCancelled)
        #expect(viewModel.cancelFailed)
        #expect(!viewModel.isCancelling)
    }
}
