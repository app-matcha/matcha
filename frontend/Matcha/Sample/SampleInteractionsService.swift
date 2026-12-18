//
//  SampleInteractionsService.swift
//  Matcha
//

#if DEBUG
    import Foundation

    /// Accepts every write and keeps it; the sample data doesn't change.
    final class SampleInteractionsService: InteractionsService {
        private(set) var sent: [Interaction] = []

        func record(_ swipe: SwipeRecord) {
            sent.append(.swipe(swipe))
        }

        func undo(swipeID: UUID) {
            sent.append(.undoSwipe(swipeID))
        }

        func reject(_ id: Restaurant.ID) {
            sent.append(.reject(id))
        }

        func save(_ id: Restaurant.ID) {
            sent.append(.save(id))
        }

        func unsave(_ id: Restaurant.ID) {
            sent.append(.unsave(id))
        }
    }
#endif
