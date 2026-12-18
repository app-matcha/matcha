//
//  ExploreSheet.swift
//  Matcha
//

import SwiftUI

/// The pull-up sheet over the Explore map. It rests over the lower part of the map or expanded over the whole
/// screen, follows the finger, and settles on the stop nearest to where a drag or flick would land.
///
/// This owns where the sheet is and hands its top edge to `ExploreSheetSurface`, which must get it as a plain
/// value for SwiftUI to animate it.
struct ExploreSheet<Header: View, Content: View, Accessory: View>: View {
    /// True when the sheet covers the map.
    @Binding var isExpanded: Bool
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

    @State private var position = ExploreSheetPosition()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ExploreSheetSurface(
            top: position.top(isExpanded: isExpanded),
            position: $position,
            isExpanded: $isExpanded.animation(reduceMotion ? nil : .snappy),
            topInset: topInset,
            keyboardTop: keyboardTop,
            header: header,
            content: content,
            accessory: accessory
        )
    }
}
