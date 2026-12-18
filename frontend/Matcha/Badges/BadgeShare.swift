//
//  BadgeShare.swift
//  Matcha
//

import SwiftUI

/// What the share sheet gets for an earned badge: the card image and a line of text.
struct BadgeShare {
    let image: Image
    let message: String
    let title: String

    @MainActor init?(progress: ListProgress, scale: CGFloat) {
        let renderer = ImageRenderer(content: ShareCard(progress: progress))
        renderer.scale = scale
        guard let cgImage = renderer.cgImage else { return nil }
        image = Image(decorative: cgImage, scale: scale)
        title = progress.list.title
        // NOTE: add "Try it:" with the App Store link once the app is listed.
        message = String(
            localized: "I finished \(progress.list.title) on Matcha 🍵",
            comment: "Badge share: message sent with the share card; the value is the list's title"
        )
    }

    /// Loads the card's place photos into `PhotoLoader`, which `ImageRenderer` draws from, as it can't wait for them.
    /// Says whether any were missing, so a card drawn before is out of date.
    @MainActor static func loadPhotos(of progress: ListProgress) async -> Bool {
        // The same size the card draws them at, as the loader keeps each size apart.
        let missing = progress.list.places.compactMap(\.photos.first)
            .filter { PhotoLoader.shared.cached($0, size: .small) == nil }
        guard !missing.isEmpty else { return false }
        PhotoLoader.shared.prefetch(missing, size: .small)
        for url in missing {
            await PhotoLoader.shared.load(url, size: .small)
        }
        return true
    }
}
