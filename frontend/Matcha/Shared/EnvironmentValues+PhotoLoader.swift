//
//  EnvironmentValues+PhotoLoader.swift
//  Matcha
//

import SwiftUI

extension EnvironmentValues {
    /// The app's photo cache; `MatchaApp` sets the one in `AppServices`.
    @Entry var photoLoader = PhotoLoader()
}
