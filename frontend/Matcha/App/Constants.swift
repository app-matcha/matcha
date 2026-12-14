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
    static let notificationsOnKey = "notificationsOn"
    static let useLocationOnKey = "useLocationOn"
    static let supabaseURL = "https://vqyzwmojbtjvxuypengi.supabase.co"
    /// Publishable, so it is safe to ship in the app bundle.
    static let supabasePublishableKey = "sb_publishable_TmRbPGA3y0jaJneKAJoe8w_uzD_vXbv"
    // NOTE: the local backend; point this at the deployed API once there is one.
    static let backendURL = "http://localhost:3000"
    static var usesBackend: Bool { UserDefaults.standard.bool(forKey: "useBackend") }
}
