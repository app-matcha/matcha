//
//  ExploreSheet.swift
//  Matcha
//

import SwiftUI

/// The pull-up sheet over the Explore map. It rests halfway over the map or expanded over the whole screen, follows
/// the finger, and settles on the stop nearest to where a drag or flick would land.
///
/// This decides where the sheet's top edge should be; `ExploreSheetSurface` draws the sheet there.
struct ExploreSheet<Header: View, Content: View, Accessory: View>: View {
    /// True when the sheet covers the map; setting it false brings the sheet back halfway.
    @Binding var isExpanded: Bool
    /// How much of the screen the halfway sheet covers from the bottom, for the map to keep clear.
    @Binding var visibleHeight: Double
    /// Where the keyboard's top edge sits on screen, or infinity without one; the sheet keeps still and makes room
    /// for it under its content.
    let keyboardTop: Double
    /// The status bar's height. The sheet is laid out from the top of the screen, so expanded it covers the status
    /// bar with its own surface and keeps its header below it.
    let topInset: Double
    @ViewBuilder let header: Header
    @ViewBuilder let content: Content
    /// Rides on the map just above the sheet's top-right corner, such as the location button.
    @ViewBuilder let accessory: Accessory

    private enum Stop {
        case halfway, expanded
    }

    @State private var stop = Stop.halfway
    @State private var height = 0.0
    /// The tab bar and home indicator under the sheet, which its background runs behind.
    @State private var bottomInset = 0.0
    /// Where a drag has the sheet's top edge, before it gives way at the ends; nil when no drag is on.
    @State private var dragTop: Double?
    /// Where the sheet's top edge was drawn as the drag began, which mid-animation is neither stop.
    @State private var dragOrigin: Double?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// How far down the screen the resting sheet starts: high enough that the second shelf shows under the first,
    /// which says there is more to scroll to, and low enough to leave the map its pins.
    private let halfwayTop = 0.3

    var body: some View {
        ExploreSheetSurface(
            top: top,
            isExpanded: stop == .expanded,
            height: height,
            topInset: topInset,
            keyboardTop: keyboardTop,
            header: header,
            content: content,
            accessory: accessory,
            onSetExpanded: { settle(on: $0 ? .expanded : .halfway) },
            onDragChanged: { translation, presentedTop in
                // Starts from where the sheet is drawn, so catching it mid-animation stops it under the finger
                // instead of jumping to the stop it was heading for.
                let origin = dragOrigin ?? presentedTop
                dragOrigin = origin
                dragTop = origin + translation
            },
            onDragEnded: { predictedTranslation in
                // Settles on the stop nearest to where the sheet would land, so a flick carries it further.
                settle(on: nearestStop(to: (dragOrigin ?? position(of: stop)) + predictedTranslation))
            },
            onDragCancelled: {
                if let dragTop { settle(on: nearestStop(to: dragTop)) }
            }
        )
        .onGeometryChange(for: Double.self) { $0.size.height } action: { height = $0 }
        .onGeometryChange(for: Double.self) { $0.safeAreaInsets.bottom } action: { bottomInset = $0 }
        // The map always keeps clear of the halfway sheet. Expanded, it's hidden; following the sheet there would
        // refit the whole region into a sliver and zoom far out as the list rises.
        .onChange(of: height - position(of: .halfway) + bottomInset, initial: true) { _, visible in
            visibleHeight = max(0, visible)
        }
        .onChange(of: isExpanded) { _, expanded in
            if expanded != (stop == .expanded) { settle(on: expanded ? .expanded : .halfway) }
        }
    }

    /// Follows the finger between the two stops, and gives way only a little past them.
    private var top: Double {
        let target = dragTop ?? position(of: stop)
        let highest = position(of: .expanded)
        let lowest = position(of: .halfway)
        if target < highest { return highest + (target - highest) / 4 }
        if target > lowest { return lowest + (target - lowest) / 4 }
        return target
    }

    private func position(of stop: Stop) -> Double {
        switch stop {
        case .expanded: 0
        case .halfway: height * halfwayTop
        }
    }

    private func nearestStop(to top: Double) -> Stop {
        abs(position(of: .expanded) - top) < abs(position(of: .halfway) - top) ? .expanded : .halfway
    }

    private func settle(on newStop: Stop) {
        withAnimation(reduceMotion ? nil : .snappy) {
            stop = newStop
            dragTop = nil
        }
        dragOrigin = nil
        isExpanded = newStop == .expanded
    }
}
