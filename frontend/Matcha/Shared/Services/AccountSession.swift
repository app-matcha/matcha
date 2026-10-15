//
//  AccountSession.swift
//  Matcha
//

import Foundation

struct AccountSession: Equatable, Sendable {
    let userID: UUID
    let isGuest: Bool
    let email: String?
}
