//
//  PlacePhoto.swift
//  Matcha
//

import SwiftUI

/// A place's photo in a white-rimmed circle, around a newly earned badge.
struct PlacePhoto: View {
    let url: URL

    var body: some View {
        RemotePhoto(url: url, size: .small)
            .clipShape(.circle)
            .overlay { Circle().strokeBorder(.white, lineWidth: 3) }
            .shadow(color: .black.opacity(0.18), radius: 5, y: 4)
            .accessibilityHidden(true)
    }
}
