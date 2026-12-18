//
//  RemotePhoto.swift
//  Matcha
//

import SwiftUI

/// A photo from the network that shows at once when `PhotoLoader` already has it.
struct RemotePhoto: View {
    let url: URL
    var size = PhotoSize.large

    /// The cache isn't observable, so the photo loaded here is kept to redraw with.
    @State private var loaded: (url: URL, image: CGImage)?

    var body: some View {
        Group {
            if let image = PhotoLoader.shared.cached(url, size: size) ?? (loaded?.url == url ? loaded?.image : nil) {
                Image(decorative: image, scale: 1)
                    .resizable()
                    .scaledToFill()
            } else {
                Color.v2Subtle
            }
        }
        .task(id: url) {
            if let image = await PhotoLoader.shared.load(url, size: size) {
                loaded = (url, image)
            }
        }
    }
}
