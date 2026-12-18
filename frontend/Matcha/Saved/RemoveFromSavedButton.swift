//
//  RemoveFromSavedButton.swift
//  Matcha
//

import SwiftUI

struct RemoveFromSavedButton: View {
    let action: () -> Void

    var body: some View {
        Button(
            String(localized: "Remove from Saved", comment: "Saved tab: removes a place from the saved places"),
            systemImage: "bookmark.slash",
            role: .destructive,
            action: action
        )
    }
}
