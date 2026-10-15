//
//  AccountGateDetails.swift
//  Matcha
//

import SwiftUI

/// What the guest gets from an account, or the booking they are about to make.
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
        case .book(let name, let time):
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    Image(systemName: "calendar")
                        .foregroundStyle(.v2Primary)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading) {
                        Text(verbatim: name)
                            .font(.matchaBodyStrong)
                            .foregroundStyle(.v2Text)
                        if let time {
                            Text(
                                "Tonight · \(time, format: .dateTime.hour().minute())",
                                comment: "Account prompt before booking: when the table is; the value is a time"
                            )
                            .font(.matchaCaption)
                            .foregroundStyle(.v2Text2)
                        }
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.v2Subtle, in: .rect(cornerRadius: 16))
                .accessibilityElement(children: .combine)
                Label("+30 leaves when you check in", systemImage: "leaf.fill")
                    .font(.matchaCaption)
                    .foregroundStyle(.v2MatchaText)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.v2MatchaTint, in: .capsule)
            }
        case .checkIn, .review:
            EmptyView()
        }
    }
}
