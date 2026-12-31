//
//  ExploreSheetStops.swift
//  Matcha
//

import CoreGraphics

/// The two places Explore's sheet rests: low enough to show the map above it, or raised to just under the search
/// field. Every distance is measured down from the raised stop.
nonisolated enum ExploreSheetStops {
    /// High enough that the whole first shelf shows above the tab bar.
    private static let restingFraction = 0.4

    /// How far down the resting sheet starts, for a raised sheet this tall.
    static func restingTop(height: Double) -> Double {
        height * restingFraction
    }

    /// Where the sheet's top edge is while a finger has moved it by `translation`. It stays between the stops.
    static func top(isRaised: Bool, translation: Double, height: Double) -> Double {
        let restingTop = restingTop(height: height)
        return min(restingTop, max(0, (isRaised ? 0 : restingTop) + translation))
    }

    /// Whether a drag leaves the sheet raised: the stop nearest to where it would land if it kept its speed, so a flick
    /// is enough.
    static func isRaised(after predictedTranslation: Double, isRaised: Bool, height: Double) -> Bool {
        top(isRaised: isRaised, translation: predictedTranslation, height: height) < restingTop(height: height) / 2
    }
}
