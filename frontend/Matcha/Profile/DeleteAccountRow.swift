//
//  DeleteAccountRow.swift
//  Matcha
//

import SwiftUI

/// The Settings row that confirms before deleting the account, with a spinner while it deletes.
struct DeleteAccountRow: View {
    @Binding var isConfirmationPresented: Bool
    let isDeleting: Bool
    let onDelete: () -> Void

    var body: some View {
        Button(role: .destructive) {
            isConfirmationPresented = true
        } label: {
            HStack {
                Text("Delete Account", comment: "Settings: button that asks to confirm deleting the account")
                Spacer()
                if isDeleting {
                    ProgressView()
                }
            }
        }
        .disabled(isDeleting)
        .confirmationDialog(
            Text("Delete your account?", comment: "Delete account confirmation: title"),
            isPresented: $isConfirmationPresented,
            titleVisibility: .visible
        ) {
            Button(role: .destructive, action: onDelete) {
                Text("Delete Account", comment: "Delete account confirmation: button that deletes the account")
            }
        } message: {
            Text(
                "Your saves, likes and reviews will be gone for good.",
                comment: "Delete account confirmation: what is lost"
            )
        }
    }
}
