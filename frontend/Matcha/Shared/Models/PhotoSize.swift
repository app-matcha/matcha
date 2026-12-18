//
//  PhotoSize.swift
//  Matcha
//

/// How large a remote photo is decoded: `small` for map pins and row photos, `medium` for cards about half the
/// screen wide, `large` for anything about as wide as the screen. A small spot then doesn't hold and scale a
/// screen-size image.
nonisolated enum PhotoSize: Sendable, CaseIterable {
    case small
    case medium
    case large

    /// The longer side, in pixels. A photo that fills a square shows only its shorter side, so each size leaves
    /// room for a 3:2 photo to cover its spot at three pixels a point.
    var maxPixelSize: Int {
        switch self {
        case .small: 400
        case .medium: 1_000
        case .large: 1_600
        }
    }
}
