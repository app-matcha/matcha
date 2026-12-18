//
//  PlacePin.swift
//  Matcha
//

import SwiftUI

/// A place on the Explore map: its photo in a white ring.
struct PlacePin: View {
    let place: ListPlace
    let action: () -> Void

    @ScaledMetric(relativeTo: .body) private var scaledSize = 44.0

    var body: some View {
        Button(action: action) {
            ListPhoto(url: place.photos.first, size: .small)
                .frame(width: min(scaledSize, Self.maxSize), height: min(scaledSize, Self.maxSize))
                .clipShape(.circle)
                .contentShape(.circle)
                .overlay { Circle().strokeBorder(.white, lineWidth: 3) }
                .shadow(color: .black.opacity(0.25), radius: 4, y: 2)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: place.name))
    }

    /// Pins grow with the text size only this far, or they would cover each other and the map.
    static let maxSize = 60.0

    /// How far a pin of the largest size reaches from its point: half its photo, then its ring's shadow.
    static let maxReach = maxSize / 2 + 6
}

#if DEBUG
    #Preview("Light") {
        PlacePin(place: SampleData.lists[0].places[0], action: NoAction.run)
            .padding()
            .background(.v2Bg)
    }
#endif
