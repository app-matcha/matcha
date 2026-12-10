//
//  VisitService.swift
//  Matcha
//

/// Simulated check-ins and reviews: each succeeds after the delay and returns the leaves earned.
final class VisitService {
    private let delay: Duration

    init(delay: Duration = .milliseconds(400)) {
        self.delay = delay
    }

    func checkIn(_ restaurantID: Restaurant.ID) async throws -> Int {
        try await Task.sleep(for: delay)
        return 30
    }

    func postReview(_ draft: ReviewDraft) async throws -> Int {
        try await Task.sleep(for: delay)
        return 50
    }
}
