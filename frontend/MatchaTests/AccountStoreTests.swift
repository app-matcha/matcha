//
//  AccountStoreTests.swift
//  MatchaTests
//

import Foundation
import Testing

@testable import Matcha

@MainActor
struct AccountStoreTests {
    private let defaults: UserDefaults
    private let auth = FakeAuthenticator()
    private let savedStore: SavedStore

    init() throws {
        defaults = try #require(UserDefaults(suiteName: "AccountStoreTests-\(UUID().uuidString)"))
        savedStore = try TestServices().savedStore(["forno-da-graca"])
    }

    @Test func startsAsGuest() {
        #expect(AccountStore(auth: auth, defaults: defaults).isGuest)
    }

    @Test func savePromptShowsOnceEver() {
        #expect(AccountStore(auth: auth, defaults: defaults).claimSavePrompt())
        #expect(!AccountStore(auth: auth, defaults: defaults).claimSavePrompt())
    }

    @Test func forgettingThePersonClearsNameAndPrompts() {
        let store = AccountStore(auth: auth, defaults: defaults)
        defaults.set("Joana", forKey: Constants.firstNameKey)
        #expect(store.claimSavePrompt())
        store.forgetPerson(savedStore: savedStore)
        #expect(defaults.string(forKey: Constants.firstNameKey) == nil)
        #expect(store.claimSavePrompt())
    }

    @Test func savePromptShowsOncePerSession() {
        let store = AccountStore(auth: auth, defaults: defaults)
        #expect(store.claimSavePrompt())
        defaults.removeObject(forKey: Constants.savePromptShownKey)
        #expect(!store.claimSavePrompt())
    }

    @Test func endOfASignedInSessionForgetsThePerson() async {
        let store = AccountStore(auth: auth, defaults: defaults)
        rememberPerson()
        auth.sessions.yield(AccountSession(userID: UUID(), isGuest: false, email: "joana@mail.pt"))
        auth.sessions.yield(nil)
        auth.sessions.finish()

        await store.observe(savedStore: savedStore)

        #expect(defaults.object(forKey: Constants.firstNameKey) == nil)
        #expect(defaults.object(forKey: Constants.savePromptShownKey) == nil)
        #expect(defaults.object(forKey: Constants.onboardingCompletedKey) == nil)
        #expect(savedStore.savedIDs.isEmpty)
        #expect(auth.guestSessionCount == 1)
        #expect(store.isGuest)
    }

    @Test func endOfAGuestSessionKeepsThePerson() async {
        let store = AccountStore(auth: auth, defaults: defaults)
        rememberPerson()
        auth.sessions.yield(AccountSession(userID: UUID(), isGuest: true, email: nil))
        auth.sessions.yield(nil)
        auth.sessions.finish()

        await store.observe(savedStore: savedStore)

        #expect(defaults.string(forKey: Constants.firstNameKey) == "Joana")
        #expect(defaults.bool(forKey: Constants.onboardingCompletedKey))
        #expect(savedStore.savedIDs == ["forno-da-graca"])
        #expect(auth.guestSessionCount == 1)
    }

    private func rememberPerson() {
        defaults.set("Joana", forKey: Constants.firstNameKey)
        defaults.set(true, forKey: Constants.savePromptShownKey)
        defaults.set(true, forKey: Constants.onboardingCompletedKey)
    }
}
