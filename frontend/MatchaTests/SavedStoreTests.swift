//
//  SavedStoreTests.swift
//  MatchaTests
//

import Testing
@testable import Matcha

@MainActor
struct SavedStoreTests {
    @Test func saveIsIdempotentAndNewestFirst() {
        let store = SavedStore(savedIDs: ["forno-da-graca"])
        store.save("ramen-koi")
        store.save("ramen-koi")
        #expect(store.savedIDs == ["ramen-koi", "forno-da-graca"])
    }
}
