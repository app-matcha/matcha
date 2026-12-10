//
//  AccountGateDetails.swift
//  Matcha
//

import SwiftUI

/// What the guest gets from an account.
struct AccountGateDetails: View {
    let gate: AccountGate

    var body: some View {
        switch gate {
        case .keepSaves:
            VStack(alignment: .leading, spacing: 12) {
                Label("Your saves and likes come with you", systemImage: "bookmark.fill")
                Label("Your taste profile keeps learning", systemImage: "sparkles")
                Label("Pick up on any phone, anytime", systemImage: "iphone")
            }
            .font(.matchaBodyStrong)
            .foregroundStyle(.v2Text)
        case .checkIn, .review:
            EmptyView()
        }
    }
}
