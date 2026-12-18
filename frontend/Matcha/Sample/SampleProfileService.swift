//
//  SampleProfileService.swift
//  Matcha
//

#if DEBUG
    import Foundation

    final class SampleProfileService: ProfileService {
        private let delay: Duration
        private var sample = UserProfile(
            name: "Joana Martins",
            username: "@joana.eats",
            memberSinceYear: 2025,
            liked: 48,
            saved: 12,
            reviews: 7,
            tasteShares: [
                TasteShare(label: String(localized: FoodCategory.pizza.title), percent: 32),
                TasteShare(label: String(localized: FoodCategory.ramen.title), percent: 18),
                TasteShare(label: String(localized: FoodCategory.seafood.title), percent: 14),
            ]
        )

        private(set) var cravings: [String] = []
        private(set) var useLocation = true

        init(delay: Duration) {
            self.delay = delay
        }

        func profile() -> UserProfile {
            sample
        }

        func refresh() -> UserProfile {
            sample
        }

        func update(name: String, username: String) async throws -> UserProfile {
            try await Task.sleep(for: delay)
            sample.name = name
            sample.username = username
            return sample
        }

        func syncName(_ name: String) {
            sample.name = name
        }

        func syncCravings(_ cravings: [String]) {
            self.cravings = cravings
        }

        func syncUseLocation(_ useLocation: Bool) {
            self.useLocation = useLocation
        }
    }
#endif
