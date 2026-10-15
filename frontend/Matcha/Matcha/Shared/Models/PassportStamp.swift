//
//  PassportStamp.swift
//  Matcha
//

import SwiftUI

nonisolated struct PassportStamp: Identifiable, Sendable {
    let id: String
    let code: String
    let areaName: String
    let tint: Color
    let isEarned: Bool
}
