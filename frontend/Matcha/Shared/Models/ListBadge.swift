//
//  ListBadge.swift
//  Matcha
//

import DeveloperToolsSupport
import SwiftUI

/// The coin a list awards: its illustration on a face in the list's colour.
nonisolated struct ListBadge: Sendable {
    let art: ImageResource
    let face: Color
    /// The darker edge of the face.
    let lip: Color
}
