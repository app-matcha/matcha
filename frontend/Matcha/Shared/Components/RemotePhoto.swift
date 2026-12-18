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
    @State private var loaded: (request: Request, image: CGImage)?

    private nonisolated struct Request: Hashable {
        let url: URL
        let size: PhotoSize
    }

    var body: some View {
        let request = Request(url: url, size: size)
        Group {
            if let image = PhotoLoader.shared.cached(url, size: size)
                ?? (loaded?.request == request ? loaded?.image : nil)
                // A page that opens from a thumbnail starts with it rather than blank.
                ?? PhotoLoader.shared.cachedAtAnySize(url) {
                Image(decorative: image, scale: 1)
                    .resizable()
                    .scaledToFill()
            } else {
                Color.v2Subtle
            }
        }
        .task(id: request) {
            if let image = await PhotoLoader.shared.load(url, size: size) {
                loaded = (request, image)
            }
        }
    }
}
