//
//  ExploreSheetHandle.swift
//  Matcha
//

import SwiftUI

/// The grabber at the top of Explore's resting sheet: tapping it raises the sheet over the map.
struct ExploreSheetHandle: View {
    let onExpand: () -> Void

    static let height = 44.0

    var body: some View {
        Button(action: onExpand) {
            Capsule()
                .fill(.v2Line)
                .frame(width: 40, height: 5)
                .frame(maxWidth: .infinity, minHeight: Self.height)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("Show list", comment: "Explore: sheet handle that raises the list over the map"))
    }
}

#Preview("Light") {
    ExploreSheetHandle {}
        .background(.v2Bg)
}

#Preview("Dark") {
    ExploreSheetHandle {}
        .background(.v2Bg)
        .preferredColorScheme(.dark)
}
