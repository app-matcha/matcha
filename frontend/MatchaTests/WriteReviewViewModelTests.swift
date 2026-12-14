//
//  WriteReviewViewModelTests.swift
//  MatchaTests
//

import Testing
@testable import Matcha

@MainActor
struct WriteReviewViewModelTests {
    private let viewModel = WriteReviewViewModel(restaurantID: "forno-da-graca", visits: VisitService(delay: .zero))

    @Test func cannotPostWithoutRating() async {
        viewModel.rating = 0
        #expect(!viewModel.canPost)
        #expect(await viewModel.post() == nil)
    }
}
