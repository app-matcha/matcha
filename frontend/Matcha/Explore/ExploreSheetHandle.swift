//
//  ExploreSheetHandle.swift
//  Matcha
//

import SwiftUI

/// The grabber at the top of Explore's resting sheet: tapping it raises the sheet over the map.
struct ExploreSheetHandle: View {
    let onExpand: () -> Void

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

    static let height: CGFloat = .minimumTapTarget
}

#if DEBUG
    #Preview("Light") {
        ExploreSheetHandle(onExpand: NoAction.run)
            .background(.v2Bg)
    }

    #Preview("Dark") {
        ExploreSheetHandle(onExpand: NoAction.run)
            .background(.v2Bg)
            .preferredColorScheme(.dark)
    }
#endif
