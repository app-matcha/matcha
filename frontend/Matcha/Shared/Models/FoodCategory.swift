//
//  FoodCategory.swift
//  Matcha
//

import Foundation

nonisolated enum FoodCategory: String, CaseIterable, Identifiable, Sendable {
    case pizza
    case ramen
    case seafood

    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .pizza: LocalizedStringResource("Pizza", comment: "Food category name on filter and taste chips")
        case .ramen: LocalizedStringResource("Ramen", comment: "Food category name on filter and taste chips")
        case .seafood: LocalizedStringResource("Seafood", comment: "Food category name on filter and taste chips")
        }
    }
}
