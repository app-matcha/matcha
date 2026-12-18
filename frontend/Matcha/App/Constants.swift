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
    static let backendURL = "https://78-47-207-167.sslip.io"
    /// A Debug build reads a different backend from this key, e.g. `-backendURL http://localhost:8080`.
    static let backendURLKey = "backendURL"
    static let logSubsystem = "com.joaodibba.matcha12"
}
