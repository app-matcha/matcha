//
//  PhotoScrim.swift
//  Matcha
//

import SwiftUI

/// Darkens the bottom of a photo so white text on it stays readable.
struct PhotoScrim: View {
    var body: some View {
        LinearGradient(
            stops: [.init(color: .clear, location: 0.35), .init(color: .black.opacity(0.7), location: 1)],
            startPoint: .top,
            endPoint: .bottom
        )
        .allowsHitTesting(false)
    }
}
