//
//  Dish.swift
//  Matcha
//

import DeveloperToolsSupport
import Foundation

nonisolated struct Dish: Identifiable, Sendable {
    let id: String
    let name: LocalizedStringResource
    var photo: ImageResource?
    var photoURL: URL?
}
