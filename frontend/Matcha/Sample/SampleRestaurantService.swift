//
//  SampleRestaurantService.swift
//  Matcha
//

#if DEBUG
    import CoreLocation

    /// Serves `SampleData` after `delay`, in the state `scenario` asks for.
    final class SampleRestaurantService: RestaurantService {
        private let scenario: SampleScenario
        private let delay: Duration
        private var hasFailedDeck = false
        private var hasDealtFirstBatch = false
        private var hasFailedSavedIDs = false
        private var hasFailedSavedPlaces = false

        init(scenario: SampleScenario, delay: Duration) {
            self.scenario = scenario
            self.delay = delay
        }

        func deck(areaID _: Area.ID, near _: CLLocationCoordinate2D?) async throws -> Deck {
            try await Task.sleep(for: delay)
            switch scenario {
            case .homeLoading:
                try await suspendUntilCancelled()
            case .homeError where !hasFailedDeck:
                hasFailedDeck = true
                throw SampleError.unavailable
            case .homeEmpty:
                return Deck(restaurants: [], isOffline: false)
            case .homeOffline:
                return Deck(restaurants: SampleData.savedRestaurantIDs.compactMap(restaurant(id:)), isOffline: true)
            case .homeRefill where !hasDealtFirstBatch:
                hasDealtFirstBatch = true
                return Deck(restaurants: Array(SampleData.restaurants.prefix(3)), isOffline: false, hasMore: true)
            case .homeRefill:
                return Deck(restaurants: Array(SampleData.restaurants.dropFirst(3)), isOffline: false)
            default:
                return Deck(restaurants: SampleData.restaurants, isOffline: false)
            }
        }

        func restaurant(id: Restaurant.ID) -> Restaurant? {
            SampleData.restaurants.first { $0.id == id } ?? SampleData.listRestaurants.first { $0.id == id }
        }

        func detail(id: Restaurant.ID) throws -> Restaurant {
            guard let restaurant = restaurant(id: id) else { throw SampleError.notFound }
            return restaurant
        }

        func restaurants(ids: [Restaurant.ID]) async throws -> [Restaurant] {
            try await Task.sleep(for: delay)
            switch scenario {
            case .savedLoading:
                try await suspendUntilCancelled()
            case .savedError where !hasFailedSavedPlaces:
                hasFailedSavedPlaces = true
                throw SampleError.unavailable
            default:
                return ids.compactMap(restaurant(id:))
            }
        }

        func savedIDs() throws -> [Restaurant.ID] {
            switch scenario {
            case .savedEmpty:
                return []
            case .savedError where !hasFailedSavedIDs:
                hasFailedSavedIDs = true
                throw SampleError.unavailable
            default:
                return SampleData.savedRestaurantIDs
            }
        }

        func areas(near _: CLLocationCoordinate2D?) -> [Area] {
            SampleData.areas
        }

        private func suspendUntilCancelled() async throws -> Never {
            while true {
                try await Task.sleep(for: .seconds(60))
            }
        }
    }
#endif
