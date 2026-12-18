//
//  RestaurantServiceTests.swift
//  MatchaTests
//

import Testing

@testable import Matcha

@MainActor
struct RestaurantServiceTests {
    private let areaID = SampleData.defaultAreaID

    @Test func deckReturnsSampleOrder() async throws {
        let deck = try await RestaurantService(scenario: .normal, delay: .zero).deck(areaID: areaID)
        let expected = ["forno-da-graca", "ramen-alfama", "sardinha-feliz", "taberna-1910", "ramen-koi"]
        #expect(deck.restaurants.map(\.id) == expected)
        #expect(!deck.isOffline)
    }

    @Test func homeErrorFailsOnceThenSucceeds() async throws {
        let service = RestaurantService(scenario: .homeError, delay: .zero)
        await #expect(throws: SampleError.unavailable) {
            try await service.deck(areaID: areaID)
        }
        let deck = try await service.deck(areaID: areaID)
        #expect(!deck.restaurants.isEmpty)
    }

    @Test func homeEmptyReturnsNoPlaces() async throws {
        let deck = try await RestaurantService(scenario: .homeEmpty, delay: .zero).deck(areaID: areaID)
        #expect(deck.restaurants.isEmpty)
    }

    @Test func homeOfflineReturnsSavedPlacesFlaggedOffline() async throws {
        let deck = try await RestaurantService(scenario: .homeOffline, delay: .zero).deck(areaID: areaID)
        #expect(deck.restaurants.map(\.id) == SampleData.savedRestaurantIDs)
        #expect(deck.isOffline)
    }

    @Test func homeRefillDealsTheSampleDeckInTwoBatches() async throws {
        let service = RestaurantService(scenario: .homeRefill, delay: .zero)
        let first = try await service.deck(areaID: areaID)
        let second = try await service.deck(areaID: areaID)

        #expect(first.hasMore)
        #expect(first.restaurants.count == 3)
        #expect(!second.hasMore)
        #expect((first.restaurants + second.restaurants).map(\.id) == SampleData.restaurants.map(\.id))
    }

    @Test func homeLoadingEndsWhenCancelled() async {
        let service = RestaurantService(scenario: .homeLoading, delay: .zero)
        let task = Task { try await service.deck(areaID: areaID) }
        task.cancel()
        await #expect(throws: CancellationError.self) {
            try await task.value
        }
    }

    @Test func restaurantsKeepRequestedOrder() async throws {
        let ids = ["ramen-koi", "forno-da-graca", "unknown", "sardinha-feliz"]
        let restaurants = try await RestaurantService(scenario: .normal, delay: .zero).restaurants(ids: ids)
        #expect(restaurants.map(\.id) == ["ramen-koi", "forno-da-graca", "sardinha-feliz"])
    }

    @Test func savedErrorFailsOnceThenSucceeds() async throws {
        let service = RestaurantService(scenario: .savedError, delay: .zero)
        await #expect(throws: SampleError.unavailable) {
            try await service.restaurants(ids: SampleData.savedRestaurantIDs)
        }
        let restaurants = try await service.restaurants(ids: SampleData.savedRestaurantIDs)
        #expect(restaurants.map(\.id) == SampleData.savedRestaurantIDs)
    }

    @Test func restaurantByIDFindsSample() {
        let restaurant = RestaurantService(scenario: .normal, delay: .zero).restaurant(id: "forno-da-graca")
        #expect(restaurant?.name == "Forno da Graça")
        #expect(restaurant?.photos.count == 5)
    }

    @Test func everyListPlaceOpensARestaurantPage() {
        let service = RestaurantService(scenario: .normal, delay: .zero)
        for place in SampleData.lists.flatMap(\.places) {
            let restaurant = service.restaurant(id: place.restaurantID)
            #expect(restaurant?.address.isEmpty == false, "\(place.restaurantID) has no address")
            #expect(restaurant?.photoURLs.isEmpty == place.photos.isEmpty, "\(place.restaurantID) photos differ")
        }
    }

    @Test func everyListPlaceHasAPhoto() {
        let service = RestaurantService(scenario: .normal, delay: .zero)
        for place in SampleData.lists.flatMap(\.places) {
            #expect(!place.photos.isEmpty, "\(place.restaurantID) has no photo on the list")
            #expect(
                service.restaurant(id: place.restaurantID)?.photoURLs.isEmpty == false,
                "\(place.restaurantID) has no photo on its page")
        }
    }

    @Test func listRestaurantCarriesDatasetDetails() throws {
        let restaurant = try #require(SampleData.listRestaurants.first { $0.id == "karater-georgian-bistro" })
        #expect(restaurant.address.hasPrefix("R. do Diário de Notícias 65"))
        #expect(!restaurant.phone.isEmpty)
        #expect(restaurant.hours.count == 7)
        #expect(!restaurant.dishes.isEmpty)
    }
}
