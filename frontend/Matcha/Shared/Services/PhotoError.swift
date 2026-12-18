//
//  PhotoError.swift
//  Matcha
//

import Foundation

nonisolated enum PhotoError: Error {
    /// The download wasn't an image ImageIO can read.
    case undecodable(URL)
}
