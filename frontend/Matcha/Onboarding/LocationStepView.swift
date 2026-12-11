//
//  LocationStepView.swift
//  Matcha
//

import SwiftUI

struct LocationStepView: View {
    let onClose: () -> Void
    let onContinue: () -> Void
    let onSkip: () -> Void

    var body: some View {
        OnboardingStepLayout(step: 2, contentAlignment: .center, onClose: onClose) {
            VStack(spacing: 16) {
                Image(.spotLocation)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 200)
                    .accessibilityHidden(true)
                Text("Where are you hungry?")
                    .font(.matchaTitle)
                    .foregroundStyle(.v2Text)
                Text("Share your location and we’ll find the best bites within walking distance.")
                    .font(.matchaBody)
                    .foregroundStyle(.v2Text2)
            }
            .multilineTextAlignment(.center)
        } actions: {
            Button("Continue", action: onContinue)
                .buttonStyle(.matchaPrimary)
            // NOTE: the area itself is picked later from Home, so the link only advances.
            Text("Rather not? [Pick an area instead](matcha://pick-area)")
                .font(.matchaCaption)
                .foregroundStyle(.v2Text3)
                .multilineTextAlignment(.center)
                .environment(\.openURL, OpenURLAction { _ in
                    onSkip()
                    return .handled
                })
        }
    }
}

#Preview {
    NavigationStack {
        LocationStepView(onClose: {}, onContinue: {}, onSkip: {})
    }
}
