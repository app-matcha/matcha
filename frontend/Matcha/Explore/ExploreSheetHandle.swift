//
//  ExploreSheetHandle.swift
//  Matcha
//

import SwiftUI

/// The grabber at the top of Explore's sheet: tapping it raises or lowers the sheet, and VoiceOver can adjust it.
struct ExploreSheetHandle: View {
    let isExpanded: Bool
    let onSetExpanded: (Bool) -> Void

    static let height = 44.0

    var body: some View {
        Button {
            onSetExpanded(!isExpanded)
        } label: {
            Capsule()
                .fill(.v2Line)
                .frame(width: 40, height: 5)
                .frame(maxWidth: .infinity, minHeight: Self.height)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            isExpanded
                ? Text("Show map", comment: "Explore: sheet handle that lowers the list to show the map")
                : Text("Show list", comment: "Explore: sheet handle that raises the list over the map")
        )
        .accessibilityValue(
            isExpanded
                ? Text("Expanded", comment: "Explore: VoiceOver value of the sheet handle when the list covers the map")
                : Text("Halfway", comment: "Explore: VoiceOver value of the sheet handle when the list is halfway up")
        )
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: onSetExpanded(true)
            case .decrement: onSetExpanded(false)
            @unknown default: break
            }
        }
    }
}

#Preview("Light") {
    ExploreSheetHandle(isExpanded: false) { _ in }
        .background(.v2Bg)
}
