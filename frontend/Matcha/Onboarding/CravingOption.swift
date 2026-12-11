//
//  CravingOption.swift
//  Matcha
//

import SwiftUI

enum CravingOption: String, CaseIterable {
    case cosy, pizza, seafood, light, brunch

    var title: LocalizedStringResource {
        switch self {
        case .cosy: "Something cosy: ramen, stews"
        case .pizza: "Pizza & Italian"
        case .seafood: "Seafood by the river"
        case .light: "Light & green"
        case .brunch: "Brunch & pastries"
        }
    }

    var systemImage: String {
        switch self {
        case .cosy: "frying.pan.fill"
        case .pizza: "fork.knife"
        case .seafood: "fish.fill"
        case .light: "leaf.fill"
        case .brunch: "cup.and.saucer.fill"
        }
    }

    var tint: Color {
        switch self {
        case .cosy: .v2Tangerine
        case .pizza: .v2Primary
        case .seafood: .v2Sky
        case .light: .v2Matcha
        case .brunch: .v2TangerineText
        }
    }
}
