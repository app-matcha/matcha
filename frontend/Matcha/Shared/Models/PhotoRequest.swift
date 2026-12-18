//
//  PhotoRequest.swift
//  Matcha
//

import Foundation

/// A remote photo at the size it is drawn. `PhotoLoader` keeps each size of a photo apart.
nonisolated struct PhotoRequest: Hashable, Sendable {
    let url: URL
    let size: PhotoSize
}
