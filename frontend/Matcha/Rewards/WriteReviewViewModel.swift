//
//  WriteReviewViewModel.swift
//  Matcha
//

import Foundation
import PhotosUI
import SwiftUI

@MainActor @Observable
final class WriteReviewViewModel {
    let restaurantID: Restaurant.ID
    var rating = 4
    var tags: Set<ReviewTag> = [.greatFood, .friendly, .dateWorthy]
    var text = ""
    var photoItem: PhotosPickerItem?
    private(set) var isPosting = false

    private let visits: VisitService

    init(restaurantID: Restaurant.ID, visits: VisitService = .init()) {
        self.restaurantID = restaurantID
        self.visits = visits
    }

    /// Only the four-star label is designed so far; other ratings show none.
    var ratingLabel: LocalizedStringResource? {
        rating == 4 ? LocalizedStringResource("Really good", comment: "Write a review: label for a 4-star rating") : nil
    }

    var canPost: Bool {
        rating > 0 && !isPosting
    }

    func toggle(_ tag: ReviewTag) {
        if tags.contains(tag) {
            tags.remove(tag)
        } else {
            tags.insert(tag)
        }
    }

    /// Returns the leaves earned, or nil when posting isn't possible or fails.
    func post() async -> Int? {
        guard canPost else { return nil }
        isPosting = true
        defer { isPosting = false }
        let draft = ReviewDraft(
            restaurantID: restaurantID,
            rating: rating,
            tags: tags,
            text: text,
            hasPhoto: photoItem != nil
        )
        return try? await visits.postReview(draft)
    }
}
