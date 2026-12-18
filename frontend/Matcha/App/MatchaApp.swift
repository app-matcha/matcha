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

    var body: some Scene {
        WindowGroup {
            Group {
                if hasCompletedOnboarding {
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
