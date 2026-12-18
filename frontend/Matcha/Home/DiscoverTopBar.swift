//
//  DiscoverTopBar.swift
//  Matcha
//

import SwiftUI

/// Home's navigation bar item: where you're eating.
struct DiscoverTopBar: ToolbarContent {
    /// Nil while the deck follows the user's location.
    let areaName: String?
    let onPickArea: () -> Void

    var body: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button(action: onPickArea) {
                HStack {
                    Image(systemName: areaName == nil ? "location.fill" : "mappin")
                    visibleLabel
                        .lineLimit(1)
                    Image(systemName: "chevron.down")
                        .imageScale(.small)
                        .foregroundStyle(.secondary)
                }
            }
            .accessibilityLabel(accessibilityLabel)
            .accessibilityInputLabels([visibleLabel, accessibilityLabel])
            .accessibilityHint(Text("Choose where you’re eating", comment: "Home: area picker button hint"))
        }
    }

    private var visibleLabel: Text {
        if let areaName {
            Text(verbatim: areaName)
        } else {
            Text("Near me", comment: "Home: top bar label while the deck follows the user's location")
        }
    }

    private var accessibilityLabel: Text {
        if let areaName {
            Text("Area: \(areaName)", comment: "Home: area picker button; the value is the area")
        } else {
            Text("Area: near me", comment: "Home: area picker button while the deck follows the user's location")
        }
    }
}

#Preview("On photo") {
    NavigationStack {
        Image(.photoPizza)
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
            .toolbar { DiscoverTopBar(areaName: "Santa Maria Maior e Misericórdia", onPickArea: NoAction.run) }
            .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

#Preview("Near me") {
    NavigationStack {
        Color.v2Bg
            .ignoresSafeArea()
            .toolbar { DiscoverTopBar(areaName: nil, onPickArea: NoAction.run) }
    }
}

#Preview("Dark") {
    NavigationStack {
        Color.v2Bg
            .ignoresSafeArea()
            .toolbar { DiscoverTopBar(areaName: "Príncipe Real", onPickArea: NoAction.run) }
    }
    .preferredColorScheme(.dark)
}
