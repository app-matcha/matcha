//
//  TasteShare.swift
//  Matcha
//

/// One cuisine's share of the places a user liked or saved.
nonisolated struct TasteShare: Hashable, Sendable {
    let label: String
    let percent: Int
}
