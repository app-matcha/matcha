//
//  ExploreSheetHandle.swift
//  Matcha
//

import SwiftUI

/// The grabber at the top of Explore's sheet: tapping it raises the sheet over the map, or lowers it again.
struct ExploreSheetHandle: View {
    let isRaised: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            Capsule()
                .fill(.v2Line)
                .frame(width: 40, height: 5)
                .frame(maxWidth: .infinity, minHeight: Self.height)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private var label: Text {
        if isRaised {
            Text("Show map", comment: "Explore: sheet handle that lowers the list to show the map")
        } else {
            Text("Show list", comment: "Explore: sheet handle that raises the list over the map")
        }
    }

    static let height: CGFloat = .minimumTapTarget
}

#if DEBUG
    #Preview("Light") {
        ExploreSheetHandle(isRaised: false, onToggle: NoAction.run)
            .background(.v2Bg)
    }

    #Preview("Dark") {
        ExploreSheetHandle(isRaised: true, onToggle: NoAction.run)
            .background(.v2Bg)
            .preferredColorScheme(.dark)
    }
#endif
