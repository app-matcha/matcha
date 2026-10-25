//
//  EarnLeavesNote.swift
//  Matcha
//

import SwiftUI

struct EarnLeavesNote: View {
    let leaves: Int

    var body: some View {
        Label {
            Text("+\(leaves) leaves when you check in", comment: "Booked: note on the leaves a check-in earns")
                .font(.matchaLabel)
                .foregroundStyle(.v2MatchaText)
        } icon: {
            Image(systemName: "leaf.fill")
                .foregroundStyle(.v2Matcha)
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(.v2MatchaTint, in: .rect(cornerRadius: 16))
    }
}

#Preview {
    EarnLeavesNote(leaves: 30)
        .padding()
}

#Preview("Dark") {
    EarnLeavesNote(leaves: 30)
        .padding()
        .preferredColorScheme(.dark)
}
