//
//  EnvironmentValues+PhotoLoader.swift
//  Matcha
//

import SwiftUI

extension EnvironmentValues {
    /// The app's photo cache; `MatchaApp` sets the one in `AppServices`.
    @Entry var photoLoader = PhotoLoader.environmentDefault
}

extension PhotoLoader {
    /// The loader a view gets before `MatchaApp` sets one, such as in a preview. It is created once, because
    /// `@Entry` would otherwise build a new cache on every read and invalidate the views that use it.
    static let environmentDefault = PhotoLoader()
}
