//
//  SignOutRow.swift
//  Matcha
//

import SwiftUI

/// The Settings row that confirms before signing out.
struct SignOutRow: View {
    @Binding var isConfirmationPresented: Bool
    let onSignOut: () -> Void

    var body: some View {
        Button {
            isConfirmationPresented = true
        } label: {
            Text("Sign Out", comment: "Settings: button that asks to confirm signing out")
        }
        .confirmationDialog(
            Text("Sign out of Matcha?", comment: "Sign out confirmation: title"),
            isPresented: $isConfirmationPresented,
            titleVisibility: .visible
        ) {
            Button(role: .destructive, action: onSignOut) {
                Text("Sign Out", comment: "Sign out confirmation: button that signs out")
            }
        } message: {
            Text(
                "Your saves stay with your account. Sign in again to see them on this phone.",
                comment: "Sign out confirmation: what happens to the person's saves"
            )
        }
    }
}
