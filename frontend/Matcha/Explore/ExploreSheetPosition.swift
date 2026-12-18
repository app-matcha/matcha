//
//  ExploreSheetPosition.swift
//  Matcha
//

import CoreGraphics

/// Where the top edge of Explore's sheet belongs: at one of its two stops, or under a finger.
nonisolated struct ExploreSheetPosition: Equatable {
    enum DragRole: Equatable {
        /// Leaves the sheet where it is: it began sideways, on a shelf, or on the expanded list, which scrolls.
        case ignored
        /// Moves the sheet. `origin` is where its top edge was drawn as the drag began, which mid-animation is
        /// neither stop; `top` is where the drag has it, before it gives way at the ends.
        case moving(origin: Double, top: Double)
        /// The sheet was sent to a stop while the finger was still down, so the rest of the drag doesn't move it.
        case released
    }

    struct Drag: Equatable {
        /// Where the finger went down, which tells one drag from another.
        let start: CGPoint
        var role: DragRole
    }

    /// How far down the screen the resting sheet starts: high enough that the second shelf shows under the first,
    /// low enough to leave the map its pins.
    static let restingTopFraction = 0.3
    /// How much of a drag past either stop is ignored.
    private static let resistance = 4.0

    /// The sheet's full height.
    var height: Double
    private(set) var drag: Drag?

    init(height: Double = 0) {
        self.height = height
    }

    var restingTop: Double {
        height * Self.restingTopFraction
    }

    /// The top edge, measured from the top of the screen. It follows the finger between the stops and gives way
    /// only a little past them.
    func top(isExpanded: Bool) -> Double {
        guard case .moving(_, let top)? = drag?.role else { return isExpanded ? 0 : restingTop }
        if top < 0 { return top / Self.resistance }
        if top > restingTop { return restingTop + (top - restingTop) / Self.resistance }
        return top
    }

    /// - Parameters:
    ///   - presentedTop: Where the top edge is drawn now. A drag starts from there, so catching the sheet
    ///     mid-animation stops it under the finger.
    ///   - movesSheet: False where a drag belongs to what is under the finger, such as the expanded list.
    mutating func dragChanged(start: CGPoint, translation: CGSize, presentedTop: Double, movesSheet: Bool) {
        if drag?.start != start {
            let isSideways = abs(translation.width) > abs(translation.height)
            let moving = DragRole.moving(origin: presentedTop, top: presentedTop + translation.height)
            drag = Drag(start: start, role: movesSheet && !isSideways ? moving : .ignored)
        } else if case .moving(let origin, _)? = drag?.role {
            drag?.role = .moving(origin: origin, top: origin + translation.height)
        }
    }

    /// Whether the sheet ends expanded when the drag lets go, or nil if the drag doesn't move the sheet.
    ///
    /// - Parameter predictedTranslation: How far the drag would travel if it kept its speed, so a flick carries the
    ///   sheet to the far stop; nil for a drag that was cancelled, which settles from where it is.
    func endsExpanded(predictedTranslation: Double?) -> Bool? {
        guard case .moving(let origin, let top)? = drag?.role else { return nil }
        let landing = predictedTranslation.map { origin + $0 } ?? top
        return landing < restingTop / 2
    }

    /// The sheet is going to a stop: a drag that is still on stops moving it.
    mutating func release() {
        if drag != nil { drag?.role = .released }
    }

    mutating func endDrag() {
        drag = nil
    }
}
