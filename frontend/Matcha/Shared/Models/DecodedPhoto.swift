//
//  DecodedPhoto.swift
//  Matcha
//

import CoreGraphics

/// A decoded photo, as a class so `NSCache` can hold it. A `CGImage` is immutable, so it's safe to share.
nonisolated final class DecodedPhoto: @unchecked Sendable {
    let image: CGImage

    init(image: CGImage) {
        self.image = image
    }
}
