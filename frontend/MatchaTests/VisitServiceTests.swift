//
//  VisitServiceTests.swift
//  MatchaTests
//

import Testing
@testable import Matcha

@MainActor
struct VisitServiceTests {
    private let service = VisitService(delay: .zero)

    @Test func checkInEarns30() async throws {
        #expect(try await service.checkIn(SampleData.upcomingBooking) == 30)
    }

    @Test func reviewEarns50() async throws {
        let draft = ReviewDraft(restaurantID: "forno-da-graca", rating: 5, tags: [.cosy], text: "", hasPhoto: false)
        #expect(try await service.postReview(draft) == 50)
    }
}
