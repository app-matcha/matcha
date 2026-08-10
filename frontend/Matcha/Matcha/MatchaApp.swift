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

    var body: some Scene {
        WindowGroup {
            if hasCompletedOnboarding {
                ContentView()
            } else {
                OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
            }
        }
    }
}
