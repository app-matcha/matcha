//
//  PhotoLoader.swift
//  Matcha
//

import Foundation
import ImageIO

/// Downloads and decodes remote photos once and keeps them in memory, so the deck can fetch the next photos and cards
/// before they're shown.
final class PhotoLoader {
    static let shared = PhotoLoader()

    /// Keyed by the photo's size and address, as the same photo is kept once per size it's shown at.
    private let cache = NSCache<NSString, DecodedPhoto>()
    private var inFlight: [NSString: Task<DecodedPhoto?, Never>] = [:]

    init() {
        // Room for about forty screen-size photos: every photo of the three cards the deck keeps ready.
        cache.totalCostLimit = 320 * 1024 * 1024
    }

    func cached(_ url: URL, size: PhotoSize = .large) -> CGImage? {
        cache.object(forKey: Self.key(url, size))?.image
    }

    /// The largest decode of the photo in memory, whatever its size, to show while the size asked for loads.
    func cachedAtAnySize(_ url: URL) -> CGImage? {
        PhotoSize.allCases.reversed().lazy.compactMap { self.cached(url, size: $0) }.first
    }

    @discardableResult
    func load(_ url: URL, size: PhotoSize = .large) async -> CGImage? {
        let key = Self.key(url, size)
        if let photo = cache.object(forKey: key) { return photo.image }
        if let task = inFlight[key] { return await task.value?.image }
        let task = Task {
            let photo = await Self.download(url, maxPixelSize: size.maxPixelSize)
            if let photo { cache.setObject(photo, forKey: key, cost: photo.image.bytesPerRow * photo.image.height) }
            inFlight[key] = nil
            return photo
        }
        inFlight[key] = task
        return await task.value?.image
    }

    func prefetch(_ urls: some Sequence<URL>, size: PhotoSize = .large) {
        for url in urls where cached(url, size: size) == nil && inFlight[Self.key(url, size)] == nil {
            Task { await load(url, size: size) }
        }
    }

    private static func key(_ url: URL, _ size: PhotoSize) -> NSString {
        "\(size.maxPixelSize) \(url.absoluteString)" as NSString
    }

    @concurrent
    private nonisolated static func download(_ url: URL, maxPixelSize: Int) async -> DecodedPhoto? {
        guard let (data, _) = try? await URLSession.shared.data(from: url),
              let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        // NOTE: decoding here, at the size it's shown, keeps the decode off the main thread when it's drawn.
        let options = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize
        ] as CFDictionary
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options).map { DecodedPhoto(image: $0) }
    }
}
