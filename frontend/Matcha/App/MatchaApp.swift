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
    @State private var savedStore = SavedStore()
    @State private var account = AccountStore()
    @State private var isLaunching = true

    var body: some Scene {
        WindowGroup {
            Group {
                if isLaunching {
                    LaunchView()
                        .task {
                            // NOTE: The launch scenario keeps the splash up so axe can capture it.
                            guard SampleScenario.current != .launch else { return }
                            try? await Task.sleep(for: .seconds(1.2))
                            isLaunching = false
                        }
                } else if hasCompletedOnboarding {
                    ContentView()
                } else {
                    OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
                }
            }
            .environment(savedStore)
            .environment(account)
            .task { await account.observe(savedStore: savedStore) }
            .task { await savedStore.refresh() }
        }
    }
}
