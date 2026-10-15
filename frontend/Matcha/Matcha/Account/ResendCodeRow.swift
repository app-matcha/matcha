//
//  ResendCodeRow.swift
//  Matcha
//

import SwiftUI

/// "Resend code in 0:24" until `availableAt`, then a button.
struct ResendCodeRow: View {
    let availableAt: Date
    let onResend: () -> Void

    @ScaledMetric(relativeTo: .headline) private var minHeight = 44.0

    var body: some View {
        // NOTE: an explicit schedule shows its first date at once, even a future one, and never
        // fires its last, so `availableAt` sits between now and distantFuture.
        TimelineView(.explicit([.now, availableAt, .distantFuture])) { context in
            if context.date >= availableAt {
                Button(action: onResend) {
                    Label {
                        Text("Send a new code", comment: "Enter code: button that emails a fresh code")
                    } icon: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .font(.matchaLabel)
                    .foregroundStyle(.v2SkyText)
                    .frame(minHeight: minHeight)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
            } else {
                Text("Resend code in \(Text(timerInterval: context.date...availableAt, countsDown: true))")
                    .font(.matchaLabel)
                    .foregroundStyle(.v2Text2)
                    .frame(minHeight: minHeight)
            }
        }
    }
}
