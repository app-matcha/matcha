//
//  GuestAccountCard.swift
//  Matcha
//

import SwiftUI

/// Always on a guest's Profile and never pops up, unlike the save prompt.
struct GuestAccountCard: View {
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: .space400) {
            HStack(alignment: .top, spacing: .space300) {
                Image(systemName: "person.crop.circle.badge.plus")
                    .font(.matchaSection)
                    .foregroundStyle(.v2MatchaText)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: .space100) {
                    Text("Make Matcha yours")
                        .font(.matchaBodyStrong)
                        .foregroundStyle(.v2Text)
                    Text("Add your email to book tables and keep your saves on any phone.")
                        .font(.matchaCaption)
                        .foregroundStyle(.v2Text2)
                }
            }
            Button("Continue with Email", action: onContinue)
                .buttonStyle(.matchaPrimary)
        }
        .padding()
        .background(.v2MatchaTint, in: .rect(cornerRadius: .radius500))
    }
}

#Preview {
    GuestAccountCard(onContinue: NoAction.run)
        .padding()
}
