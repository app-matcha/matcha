//
//  GuestAccountCard.swift
//  Matcha
//

import SwiftUI

/// Always on a guest's Profile and never pops up, unlike the save prompt.
struct GuestAccountCard: View {
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "person.crop.circle.badge.plus")
                    .font(.matchaSection)
                    .foregroundStyle(.v2MatchaText)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Make Matcha yours")
                        .font(.matchaBodyStrong)
                        .foregroundStyle(.v2Text)
                    Text("Add your email to book tables, earn leaves and fill your passport.")
                        .font(.matchaCaption)
                        .foregroundStyle(.v2Text2)
                }
            }
            Button("Continue with email", action: onContinue)
                .buttonStyle(.matchaPrimary)
        }
        .padding()
        .background(.v2MatchaTint, in: .rect(cornerRadius: 20))
    }
}

#Preview {
    GuestAccountCard {}
        .padding()
}
