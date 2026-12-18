//
//  RemotePhoto.swift
//  Matcha
//

import SwiftUI

/// A photo from the network that shows at once when `PhotoLoader` already has it.
struct RemotePhoto: View {
    let url: URL
    var size = PhotoSize.large

    @Environment(\.photoLoader) private var photoLoader
    /// The cache isn't observable, so the photo loaded here is kept to redraw with.
    @State private var loaded: (request: PhotoRequest, image: CGImage)?

    var body: some View {
        let request = PhotoRequest(url: url, size: size)
        Group {
            if let image = photoLoader.cached(url, size: size)
                ?? (loaded?.request == request ? loaded?.image : nil)
                // A page that opens from a thumbnail starts with it rather than blank.
                ?? photoLoader.cachedAtAnySize(url)
            {
                Image(decorative: image, scale: 1)
                    .resizable()
                    .scaledToFill()
            } else {
                Color.v2Subtle
            }
        }
        .task(id: request) {
            if let image = await photoLoader.load(url, size: size) {
                loaded = (request, image)
            }
        }
    }
}
