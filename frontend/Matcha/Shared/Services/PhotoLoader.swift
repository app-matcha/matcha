//
//  PhotoLoader.swift
//  Matcha
//

import CoreGraphics
import Foundation
import ImageIO
import OSLog

/// Downloads and decodes remote photos once and keeps the latest ones in memory, so the deck can fetch the next photos
/// and cards before they're shown. The app shares one through the environment.
final class PhotoLoader {
    private let session: URLSession
    private let logger = Logger(subsystem: Constants.logSubsystem, category: "photos")
    private var images: [URL: CGImage] = [:]

    /// Least recently used first.
    private var order: [URL] = []
    private var inFlight: [URL: Task<Void, Never>] = [:]

    init(session: URLSession = .shared) {
        self.session = session
    }

    private static let capacity = 60

    /// About screen size: decoding here keeps the full-size decode off the main thread when the photo is drawn.
    nonisolated private static let maxPixelSize = 1_600

    func cached(_ url: URL) -> CGImage? {
        images[url]
    }

    @discardableResult
    func load(_ url: URL) async -> CGImage? {
        if let image = images[url] {
            touch(url)
            return image
        }
        if let task = inFlight[url] {
            await task.value
            return images[url]
        }
        let session = session
        let task = Task {
            do {
                let image = try await Self.download(url, session: session)
                store(image, for: url)
            } catch {
                logger.warning("Couldn’t load a photo: \(error.localizedDescription)")
            }
            inFlight[url] = nil
        }
        inFlight[url] = task
        await task.value
        return images[url]
    }

    func prefetch(_ urls: some Sequence<URL>) {
        for url in urls where images[url] == nil && inFlight[url] == nil {
            Task { await load(url) }
        }
    }

    private func store(_ image: CGImage, for url: URL) {
        images[url] = image
        touch(url)
        while order.count > Self.capacity {
            images[order.removeFirst()] = nil
        }
    }

    private func touch(_ url: URL) {
        order.removeAll { $0 == url }
        order.append(url)
    }

    @concurrent
    nonisolated private static func download(_ url: URL, session: URLSession) async throws -> sending CGImage {
        let (data, _) = try await session.data(from: url)
        let options =
            [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceShouldCacheImmediately: true,
                kCGImageSourceThumbnailMaxPixelSize: maxPixelSize,
            ] as CFDictionary
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
            let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options)
        else {
            throw PhotoError.undecodable(url)
        }
        return image
    }
}
