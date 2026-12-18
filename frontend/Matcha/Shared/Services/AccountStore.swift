//
//  AccountStore.swift
//  Matcha
//

import Foundation
import OSLog
import Observation

/// Whether the person is a guest, kept in step with the Supabase session.
@MainActor
@Observable
final class AccountStore {
    private(set) var isGuest = true
    private(set) var email: String?
    /// The design asks at most once per session; a required gate still asks after "Not now".
    private var hasPromptedThisSession = false
    private let auth: any Authenticator
    private let defaults: UserDefaults
    private let logger = Logger(subsystem: Constants.logSubsystem, category: "account")

    init(auth: any Authenticator, defaults: UserDefaults = .standard) {
        self.auth = auth
        self.defaults = defaults
    }

    /// Forgets the last person's name, prompt history, onboarding and saves, so the next one starts fresh.
    func forgetPerson(savedStore: SavedStore) {
        hasPromptedThisSession = false
        defaults.removeObject(forKey: Constants.savePromptShownKey)
        defaults.removeObject(forKey: Constants.firstNameKey)
        defaults.removeObject(forKey: Constants.onboardingCompletedKey)
        savedStore.removeAll()
    }

    /// True once ever, on a guest's first save, unless something already asked this session.
    func claimSavePrompt() -> Bool {
        guard isGuest, !hasPromptedThisSession, !defaults.bool(forKey: Constants.savePromptShownKey) else {
            return false
        }
        hasPromptedThisSession = true
        defaults.set(true, forKey: Constants.savePromptShownKey)
        return true
    }

    /// Runs for the app's lifetime. A missing session (first launch, sign-out) becomes a new guest,
    /// and any end of a signed-in session forgets that person.
    func observe(savedStore: SavedStore) async {
        var previous: AccountSession?
        for await session in auth.sessionChanges() {
            isGuest = session?.isGuest ?? true
            email = session?.email
            if let previous, !previous.isGuest, session?.userID != previous.userID {
                forgetPerson(savedStore: savedStore)
            }
            previous = session
            if session == nil {
                await startGuestSession()
            }
        }
    }

    /// Offline, the guest starts with the first request that needs a session instead.
    private func startGuestSession() async {
        do {
            try await auth.startGuestSession()
        } catch {
            logger.warning("Couldn’t start a guest session: \(error.localizedDescription)")
        }
    }
}
