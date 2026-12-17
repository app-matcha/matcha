//
//  PlacePin.swift
//  Matcha
//

import SwiftUI

/// A place on the Explore map: its photo in a white ring.
struct PlacePin: View {
    let place: ListPlace
    let action: () -> Void

    @ScaledMetric(relativeTo: .body) private var size = 44.0

    var body: some View {
        Button(action: action) {
            Group {
                if let photo = place.photos.first {
                    Image(photo)
                        .resizable()
                        .scaledToFill()
                } else {
                    Color.v2Subtle
                }
            }
            .frame(width: size, height: size)
            .clipShape(.circle)
            .overlay { Circle().strokeBorder(.white, lineWidth: 3) }
            .shadow(color: .black.opacity(0.25), radius: 4, y: 2)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: place.name))
    }
}

#Preview("Light") {
    PlacePin(place: SampleData.lists[0].places[0]) {}
        .padding()
        .background(.v2Bg)
}
