//
//  PhotoSize.swift
//  Matcha
//

/// How large a remote photo is decoded: `small` for map pins and row photos, `medium` for cards about half the
/// screen wide, `large` for anything about as wide as the screen. A small spot then doesn't hold and scale a
/// screen-size image.
nonisolated enum PhotoSize: Sendable {
    case small, medium, large

    /// The longer side, in pixels.
    var maxPixelSize: Int {
        switch self {
        case .small: 320
        case .medium: 800
        case .large: 1600
        }
    }
}
