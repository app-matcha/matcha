//
//  ExploreSheetDrag.swift
//  Matcha
//

import SwiftUI

/// A finger on Explore's sheet. What it does is settled as it starts to move and doesn't change until it lifts.
nonisolated struct ExploreSheetDrag: Equatable {
    /// False for a drag that belongs to what is under the finger: a shelf scrolling sideways, or the raised list.
    let movesSheet: Bool
    private(set) var translation: Double
    private(set) var predictedTranslation: Double

    /// `isOnSheet` is false where an up or down drag scrolls the list.
    init(_ value: DragGesture.Value, isOnSheet: Bool) {
        movesSheet = isOnSheet && abs(value.translation.height) > abs(value.translation.width)
        translation = value.translation.height
        predictedTranslation = value.predictedEndTranslation.height
    }

    mutating func update(_ value: DragGesture.Value) {
        translation = value.translation.height
        predictedTranslation = value.predictedEndTranslation.height
    }
}
