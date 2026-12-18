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

    // swiftlint:disable:next legacy_objc_type - NSCache needs a class for its keys
    private let cache = NSCache<NSURL, DecodedPhoto>()
    private var inFlight: [URL: Task<DecodedPhoto?, Never>] = [:]

    init() {
        cache.countLimit = 60
    }

    func cached(_ url: URL) -> CGImage? {
        // swiftlint:disable:next legacy_objc_type - NSCache needs a class for its keys
        cache.object(forKey: url as NSURL)?.image
    }

    @discardableResult
    func load(_ url: URL) async -> CGImage? {
        if let image = cached(url) { return image }
        if let task = inFlight[url] { return await task.value?.image }
        let task = Task {
            let photo = await Self.download(url)
            // swiftlint:disable:next legacy_objc_type - NSCache needs a class for its keys
            if let photo { cache.setObject(photo, forKey: url as NSURL) }
            inFlight[url] = nil
            return photo
        }
        inFlight[url] = task
        return await task.value?.image
    }

    func prefetch(_ urls: some Sequence<URL>) {
        for url in urls where cached(url) == nil && inFlight[url] == nil {
            Task { await load(url) }
        }
    }

    @concurrent
    nonisolated private static func download(_ url: URL) async -> DecodedPhoto? {
        guard let (data, _) = try? await URLSession.shared.data(from: url),
            let source = CGImageSourceCreateWithData(data as CFData, nil)
        else { return nil }
        // NOTE: decoding here, at about screen size, keeps the full-size decode off the main thread when it's drawn.
        let options =
            [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceShouldCacheImmediately: true,
                kCGImageSourceThumbnailMaxPixelSize: 1600,
            ] as CFDictionary
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options).map { DecodedPhoto(image: $0) }
    }
}
