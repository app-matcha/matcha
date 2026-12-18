//
//  PhotoScrim.swift
//  Matcha
//

import SwiftUI

/// Goes behind white text on a photo: dark under the whole text, fading out above it, so the text stays readable
/// however tall it grows.
struct PhotoScrim: View {
    private let shade = Color.black.opacity(0.6)
    private let fade = 48.0

    var body: some View {
        VStack(spacing: 0) {
            LinearGradient(colors: [.clear, shade], startPoint: .top, endPoint: .bottom)
                .frame(height: fade)
            shade
        }
        .padding(.top, -fade)
        .allowsHitTesting(false)
    }
}
