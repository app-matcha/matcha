//
//  RemotePhoto.swift
//  Matcha
//

import SwiftUI

/// A photo from the network that shows at once when `PhotoLoader` already has it.
struct RemotePhoto: View {
    let url: URL

    @Environment(\.photoLoader) private var photoLoader
    /// The cache isn't observable, so the photo loaded here is kept to redraw with.
    @State private var loaded: (url: URL, image: CGImage)?

    var body: some View {
        Group {
            if let image = photoLoader.cached(url) ?? (loaded?.url == url ? loaded?.image : nil) {
                Image(decorative: image, scale: 1)
                    .resizable()
                    .scaledToFill()
            } else {
                Color.v2Subtle
            }
        }
        .task(id: url) {
            if let image = await photoLoader.load(url) {
                loaded = (url, image)
            }
        }
    }
}
