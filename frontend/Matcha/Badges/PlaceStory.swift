//
//  PlaceStory.swift
//  Matcha
//

import SwiftUI

/// One place of a finished list, shown big for a moment before its photo flies into the ring.
struct PlaceStory: View {
    let place: ListPlace

    var body: some View {
        VStack(spacing: .space200) {
            if let url = place.photos.first {
                PlacePhoto(url: url)
                    .frame(width: 84, height: 84)
            }
            Text(verbatim: place.name)
                .font(.matchaTitleSmall)
                .foregroundStyle(.v2Text)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(maxWidth: 300)
        }
        .allowsHitTesting(false)
    }
}
