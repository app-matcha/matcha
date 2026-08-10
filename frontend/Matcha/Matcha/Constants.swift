//
//  Constants.swift
//  Matcha
//
//  Created by João Miranda on 12/02/2026.
//

import Foundation
import SwiftUI

struct Constants {
    static let onboardingCompletedKey = "hasCompletedOnboarding"

    static let homeString = "Home"
    static let savedString = "Saved"
    static let RewardsString = "Rewards"
    static let profileString = "Profile"
    
    static let houseIconString = "house"
    static let heartIconString = "heart"
    static let starIconString = "star"
    static let personIconString = "person"
}

extension Text {
    func ghostButton() -> some View {
        self
            .frame(width: 100, height: 50)
            .foregroundStyle(.black)
            .bold()
            .background{
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(.matchaOrange ,lineWidth: 5)
            }
    }
}
