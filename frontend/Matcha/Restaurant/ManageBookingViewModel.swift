//
//  ManageBookingViewModel.swift
//  Matcha
//

import Foundation

@MainActor
@Observable
final class ManageBookingViewModel {
    private(set) var isCancelling = false
    private(set) var cancelFailed = false

    private let service: BookingService

    init(service: BookingService = .init()) {
        self.service = service
    }

    /// Returns true once the booking is cancelled; sets `cancelFailed` otherwise.
    func cancel(_ booking: Booking) async -> Bool {
        isCancelling = true
        cancelFailed = false
        defer { isCancelling = false }
        do {
            try await service.cancel(booking)
            return true
        } catch {
            cancelFailed = true
            return false
        }
    }
}
