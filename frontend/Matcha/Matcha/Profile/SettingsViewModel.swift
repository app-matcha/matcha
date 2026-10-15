//
//  SettingsViewModel.swift
//  Matcha
//

import Foundation
import Observation

@MainActor @Observable
final class SettingsViewModel {
    // NOTE: the toggles are session-only sample state until a settings API exists.
    var notificationsOn = true
    var useLocationOn = true
    var isDeleteDialogPresented = false
    private(set) var isDeleting = false
    private(set) var deleteError: LocalizedStringResource?

    private let auth: any Authenticator

    init(auth: any Authenticator = AuthService()) {
        self.auth = auth
    }

    func signOut() async {
        // NOTE: signOut(scope: .local) clears the session even offline, so the error is ignored.
        try? await auth.signOut()
    }

    /// Closes the dialog and returns true once the account is gone; leaves it open on failure.
    func deleteAccount() async -> Bool {
        isDeleting = true
        deleteError = nil
        defer { isDeleting = false }
        do {
            try await auth.deleteAccount()
        } catch {
            deleteError = LocalizedStringResource(
                "Couldn’t delete your account. Check your connection and try again.",
                comment: "Delete account dialog: error when deleting fails"
            )
            return false
        }
        isDeleteDialogPresented = false
        return true
    }
}
