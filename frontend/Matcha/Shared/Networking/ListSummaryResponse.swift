//
//  ListSummaryResponse.swift
//  Matcha
//

import Foundation

nonisolated struct ListSummaryResponse: Decodable, Sendable {
    let slug: String
    let featured: Bool
}
