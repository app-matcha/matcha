//
//  PhotoSize.swift
//  Matcha
//

/// How large a remote photo is decoded, so a small spot doesn't hold and scale a screen-size image.
nonisolated enum PhotoSize: Sendable {
    /// Map pins and the photo of a row.
    case small
    /// A card in a shelf, about half the screen wide.
    case medium
    /// Anything about as wide as the screen.
    case large

    /// The longer side, in pixels.
    var maxPixelSize: Int {
        switch self {
        case .small: 320
        case .medium: 640
        case .large: 1600
        }
    }
}
