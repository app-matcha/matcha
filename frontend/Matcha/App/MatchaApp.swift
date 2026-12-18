//
//  MatchaApp.swift
//  Matcha
//
//  Created by João Miranda on 12/02/2026.
//

import SwiftUI

@main
struct MatchaApp: App {
    @AppStorage(Constants.onboardingCompletedKey) private var hasCompletedOnboarding = false
    @State private var services: AppServices
    @State private var savedStore: SavedStore
    @State private var account: AccountStore

    init() {
        let services = Self.makeServices(defaults: .standard)
        _services = State(initialValue: services)
        _savedStore = State(
            initialValue: SavedStore(restaurants: services.restaurants, interactions: services.interactions)
        )
        _account = State(initialValue: AccountStore(auth: services.auth))
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if hasCompletedOnboarding {
                    ContentView(services: services)
                } else {
                    OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding, services: services)
                }
            }
            .environment(services)
            .environment(\.photoLoader, services.photos)
            .environment(savedStore)
            .environment(account)
            .task { await account.observe(savedStore: savedStore) }
            .task { await savedStore.refresh() }
        }
    }

    /// The live services; a Debug build launched with `-sampleScenario <case>` runs on sample data instead.
    private static func makeServices(defaults: UserDefaults) -> AppServices {
        #if DEBUG
            if let scenario = SampleScenario.launchScenario(from: defaults) {
                return .sample(scenario)
            }
        #endif
        return .live(backendURL: backendURL(defaults: defaults), defaults: defaults)
    }

    /// A Debug build launched with `-backendURL <url>` talks to that backend instead.
    private static func backendURL(defaults: UserDefaults) -> URL {
        #if DEBUG
            if let override = defaults.string(forKey: Constants.backendURLKey).flatMap(URL.init(string:)) {
                return override
            }
        #endif
        guard let url = URL(string: Constants.backendURL) else {
            // Unrecoverable: a typo in Constants.
            fatalError("Constants.backendURL is not a valid URL")
        }
        return url
    }
}
