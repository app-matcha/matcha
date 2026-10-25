//
//  WriteReviewViewModelTests.swift
//  MatchaTests
//

import Foundation
import Testing
@testable import Matcha

@MainActor
struct WriteReviewViewModelTests {
    private let viewModel = WriteReviewViewModel(restaurantID: "forno-da-graca", visits: VisitService(delay: .zero))

    @Test func defaultsMatchFrame() {
        #expect(viewModel.rating == 4)
        #expect(viewModel.tags == [.greatFood, .friendly, .dateWorthy])
        #expect(viewModel.text.isEmpty)
        #expect(viewModel.canPost)
    }

    @Test func toggleTagAddsThenRemoves() {
        viewModel.toggle(.quick)
        #expect(viewModel.tags.contains(.quick))
        viewModel.toggle(.quick)
        #expect(!viewModel.tags.contains(.quick))
    }

    @Test func cannotPostWithoutRating() async {
        viewModel.rating = 0
        #expect(!viewModel.canPost)
        #expect(await viewModel.post() == nil)
    }

    @Test func postReturns50Leaves() async {
        #expect(await viewModel.post() == 50)
        #expect(!viewModel.isPosting)
    }

    @Test func ratingLabelForFourIsReallyGood() throws {
        let label = try #require(viewModel.ratingLabel)
        #expect(String(localized: label) == "Really good")
    }
}
