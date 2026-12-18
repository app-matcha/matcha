//
//  PhotoLoader.swift
//  Matcha
//

import CoreGraphics
import Foundation
import ImageIO
import OSLog

/// Downloads and decodes remote photos once per size and keeps the latest ones in memory, so the deck can fetch the
/// next photos and cards before they're shown. The app shares one through the environment.
final class PhotoLoader {
    private let session: URLSession
    private let logger = Logger(subsystem: Constants.logSubsystem, category: "photos")
    private var images: [PhotoRequest: CGImage] = [:]

    /// Least recently used first.
    private var order: [PhotoRequest] = []
    private var bytes = 0
    private var inFlight: [PhotoRequest: Task<Void, Never>] = [:]

    init(session: URLSession = .shared) {
        self.session = session
    }

    /// Room for about forty screen-size photos: every photo of the three cards the deck keeps ready.
    private static let capacity = 320 * 1_024 * 1_024

    func cached(_ url: URL, size: PhotoSize = .large) -> CGImage? {
        images[PhotoRequest(url: url, size: size)]
    }

    /// The largest decode of the photo in memory, whatever its size, to show while the size asked for loads.
    func cachedAtAnySize(_ url: URL) -> CGImage? {
        for size in PhotoSize.allCases.reversed() {
            if let image = cached(url, size: size) { return image }
        }
        return nil
    }

    @discardableResult
    func load(_ url: URL, size: PhotoSize = .large) async -> CGImage? {
        let request = PhotoRequest(url: url, size: size)
        if let image = images[request] {
            touch(request)
            return image
        }
        if let task = inFlight[request] {
            await task.value
            return images[request]
        }
        let session = session
        let task = Task {
            do {
                let image = try await Self.download(request, session: session)
                store(image, for: request)
            } catch {
                logger.warning("Couldn’t load a photo: \(error.localizedDescription)")
            }
            inFlight[request] = nil
        }
        inFlight[request] = task
        await task.value
        return images[request]
    }

    func prefetch(_ urls: some Sequence<URL>, size: PhotoSize = .large) {
        for url in urls {
            let request = PhotoRequest(url: url, size: size)
            if images[request] == nil, inFlight[request] == nil {
                Task { await load(url, size: size) }
            }
        }
    }

    private func store(_ image: CGImage, for request: PhotoRequest) {
        images[request] = image
        bytes += Self.bytes(of: image)
        touch(request)
        // The photo just stored stays, even when it alone is over the limit.
        while bytes > Self.capacity, order.count > 1 {
            if let evicted = images.removeValue(forKey: order.removeFirst()) {
                bytes -= Self.bytes(of: evicted)
            }
        }
    }

    private func touch(_ request: PhotoRequest) {
        order.removeAll { $0 == request }
        order.append(request)
    }

    private static func bytes(of image: CGImage) -> Int {
        image.bytesPerRow * image.height
    }

    @concurrent
    nonisolated private static func download(
        _ request: PhotoRequest,
        session: URLSession
    ) async throws -> sending CGImage {
        let (data, _) = try await session.data(from: request.url)
        // NOTE: decoding here, at the size it's shown, keeps the decode off the main thread when the photo is drawn.
        let options =
            [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceShouldCacheImmediately: true,
                kCGImageSourceThumbnailMaxPixelSize: request.size.maxPixelSize,
            ] as CFDictionary
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
            let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options)
        else {
            throw PhotoError.undecodable(request.url)
        }
        return image
    }
}
