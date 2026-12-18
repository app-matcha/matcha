//
//  SavedStoreTests.swift
//  MatchaTests
//

import Foundation
import Testing

@testable import Matcha

@MainActor
struct SavedStoreTests {
    @Test func toggleAddsThenRemoves() {
        let store = SavedStore(savedIDs: [])
        store.toggle("ramen-koi")
        #expect(store.isSaved("ramen-koi"))
        store.toggle("ramen-koi")
        #expect(!store.isSaved("ramen-koi"))
    }

    @Test func saveIsIdempotentAndNewestFirst() {
        let store = SavedStore(savedIDs: ["forno-da-graca"])
        store.save("ramen-koi")
        store.save("ramen-koi")
        #expect(store.savedIDs == ["ramen-koi", "forno-da-graca"])
    }

    @Test func refreshRecordsAFailureUntilItSucceeds() async {
        let store = SavedStore(
            savedIDs: ["forno-da-graca"],
            restaurants: RestaurantService(scenario: .savedError, delay: .zero)
        )
        await store.refresh()
        #expect(store.hasRefreshFailed)
        #expect(store.savedIDs == ["forno-da-graca"])

        await store.refresh()
        #expect(!store.hasRefreshFailed)
    }

    @Test func savedEmptyScenarioStartsEmpty() {
        // NOTE: synchronous on the main actor, so no other test can read the shared defaults in between.
        UserDefaults.standard.set(SampleScenario.savedEmpty.rawValue, forKey: SampleScenario.defaultsKey)
        defer { UserDefaults.standard.removeObject(forKey: SampleScenario.defaultsKey) }
        #expect(SavedStore().savedIDs.isEmpty)
    }
}
