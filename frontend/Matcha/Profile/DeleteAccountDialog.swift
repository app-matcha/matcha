//
//  DeleteAccountDialog.swift
//  Matcha
//

import SwiftUI

// NOTE: a custom card, not an alert, because it carries the spot illustration.
struct DeleteAccountDialog: View {
    let leaves: Int
    let isDeleting: Bool
    var error: LocalizedStringResource?
    let onDelete: () -> Void
    let onKeep: () -> Void

    @ScaledMetric(relativeTo: .largeTitle) private var illustrationHeight = 180.0

    var body: some View {
        let card = VStack(spacing: 16) {
            Image(.spotGoodbye)
                .resizable()
                .scaledToFit()
                .frame(maxHeight: illustrationHeight)
                .accessibilityHidden(true)
            Text("Delete your account?", comment: "Delete account dialog: title")
                .font(.matchaHeadline)
                .foregroundStyle(.v2Text)
                .accessibilityAddTraits(.isHeader)
            Text(
                // swiftlint:disable:next line_length
                "Your saves, reviews, \(leaves, format: .number) leaves and passport stamps will be gone for good. Upcoming bookings are cancelled.",
                comment: "Delete account dialog: what is lost; the value is the leaves balance"
            )
            .font(.matchaBody)
            .foregroundStyle(.v2Text2)
            if let error {
                Label {
                    Text(error)
                } icon: {
                    Image(systemName: "exclamationmark.circle.fill")
                }
                .font(.matchaCaption)
                .foregroundStyle(.v2Error)
            }
            VStack(spacing: 12) {
                Button(role: .destructive, action: onDelete) {
                    Text("Delete account", comment: "Delete account dialog: destructive button that confirms")
                }
                .buttonStyle(.matchaPrimary)
                .disabled(isDeleting)
                Button(action: onKeep) {
                    Text("Keep my account", comment: "Delete account dialog: button that closes the dialog")
                }
                .buttonStyle(.matchaSecondary)
                .disabled(isDeleting)
            }
            .padding(.top, 8)
        }
        .multilineTextAlignment(.center)
        .padding(24)

        ZStack {
            Button(action: onKeep) {
                Color.black.opacity(0.4)
            }
            .buttonStyle(.plain)
            .disabled(isDeleting)
            .ignoresSafeArea()
            .accessibilityHidden(true)

            ViewThatFits(in: .vertical) {
                card
                ScrollView { card }
            }
            .background(.v2Surface, in: .rect(cornerRadius: 28))
            .padding(24)
            .accessibilityElement(children: .contain)
            .accessibilityAddTraits(.isModal)
            .accessibilityAction(.escape) {
                if !isDeleting { onKeep() }
            }
        }
    }
}

#Preview("Light") {
    DeleteAccountDialog(leaves: 1250, isDeleting: false, onDelete: {}, onKeep: {})
}

#Preview("Dark") {
    DeleteAccountDialog(leaves: 1250, isDeleting: false, onDelete: {}, onKeep: {})
        .preferredColorScheme(.dark)
}

#Preview("AX3") {
    DeleteAccountDialog(leaves: 1250, isDeleting: false, onDelete: {}, onKeep: {})
        .dynamicTypeSize(.accessibility3)
}
