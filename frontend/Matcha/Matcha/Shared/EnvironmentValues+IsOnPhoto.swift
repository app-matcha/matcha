//
//  EnvironmentValues+IsOnPhoto.swift
//  Matcha
//

import SwiftUI

extension EnvironmentValues {
    /// True inside a `GlassPill`, where labels switch to white to stay legible over a photo.
    @Entry var isOnPhoto = false
}
