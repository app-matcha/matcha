//
//  SavedStoreTests.swift
//  MatchaTests
//

import Foundation
import Testing

@testable import Matcha

@MainActor
struct SavedStoreTests {
    @Test func toggleSavesThenUnsavesAndSendsBoth() async throws {
        let services = try TestServices()
        let store = services.savedStore()

        store.toggle("ramen-koi")
        #expect(store.isSaved("ramen-koi"))
        store.toggle("ramen-koi")
        #expect(!store.isSaved("ramen-koi"))

        #expect(await services.sent() == [.save("ramen-koi"), .unsave("ramen-koi")])
    }

    @Test func saveIsIdempotentAndNewestFirst() async throws {
        let services = try TestServices()
        let store = services.savedStore(["forno-da-graca"])

        store.save("ramen-koi")
        store.save("ramen-koi")

        #expect(store.savedIDs == ["ramen-koi", "forno-da-graca"])
        #expect(await services.sent() == [.save("ramen-koi")])
    }

    @Test func refreshTakesTheServersList() async throws {
        let services = try TestServices()
        let store = services.savedStore(["forno-da-graca"])

        await store.refresh()

        #expect(store.savedIDs == SampleData.savedRestaurantIDs)
        #expect(!store.hasRefreshFailed)
    }

    @Test func failedRefreshKeepsWhatIsKnownUntilOneSucceeds() async throws {
        let services = try TestServices(scenario: .savedError)
        let store = services.savedStore(["forno-da-graca"])

        await store.refresh()
        #expect(store.hasRefreshFailed)
        #expect(store.savedIDs == ["forno-da-graca"])

        await store.refresh()
        #expect(!store.hasRefreshFailed)
    }
}
