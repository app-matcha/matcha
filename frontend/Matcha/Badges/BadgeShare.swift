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
}
