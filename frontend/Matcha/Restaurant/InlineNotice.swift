//
//  InlineNotice.swift
//  Matcha
//

import SwiftUI

struct InlineNotice: View {
    let systemImage: String
    let message: LocalizedStringResource

    var body: some View {
        Label {
            Text(message)
                .font(.matchaLabelSmall)
                .foregroundStyle(.v2Text)
        } icon: {
            Image(systemName: systemImage)
                .foregroundStyle(.v2Error)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.v2ErrorTint, in: .rect(cornerRadius: 16))
    }
}

#Preview {
    InlineNotice(systemImage: "calendar.badge.exclamationmark", message: "Fully booked tonight.")
        .padding()
}

#Preview("Dark") {
    InlineNotice(systemImage: "calendar.badge.exclamationmark", message: "Fully booked tonight.")
        .padding()
        .preferredColorScheme(.dark)
}
