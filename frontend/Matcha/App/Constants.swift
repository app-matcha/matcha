//
//  Constants.swift
//  Matcha
//
//  Created by João Miranda on 12/02/2026.
//

import Foundation

enum Constants {
    static let onboardingCompletedKey = "hasCompletedOnboarding"
    static let savePromptShownKey = "hasShownSavePrompt"
    static let firstNameKey = "firstName"
    static let useLocationOnKey = "useLocationOn"
    static let termsURL = "https://matcha.app/terms"
    static let privacyPolicyURL = "https://matcha.app/privacy"
    static let supportURL = "https://matcha.app/support"
    static let supabaseURL = "https://vqyzwmojbtjvxuypengi.supabase.co"
    /// Publishable, so it is safe to ship in the app bundle.
    static let supabasePublishableKey = "sb_publishable_TmRbPGA3y0jaJneKAJoe8w_uzD_vXbv"
    static let backendURL = UserDefaults.standard.string(forKey: "backendURL") ?? "https://78-47-207-167.sslip.io"
    /// False in tests, SwiftUI previews and Debug launches with `-sampleScenario`, which run on SampleData.
    static var usesBackend: Bool {
        let environment = ProcessInfo.processInfo.environment
        return environment["XCTestConfigurationFilePath"] == nil
            && environment["XCODE_RUNNING_FOR_PREVIEWS"] != "1"
            && UserDefaults.standard.string(forKey: SampleScenario.defaultsKey) == nil
    }
}
