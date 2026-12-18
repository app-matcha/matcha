//
//  LocationStepView.swift
//  Matcha
//

import SwiftUI

struct LocationStepView: View {
    let onContinue: () -> Void

    var body: some View {
        OnboardingStepLayout(step: 2, contentAlignment: .center) {
            VStack(spacing: .space400) {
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
            // NOTE: App Review rejects a skip on a permission pre-prompt; people decline in the iOS alert.
            Button("Continue", action: onContinue)
                .buttonStyle(.matchaPrimary)
        }
    }
}

#Preview {
    NavigationStack {
        LocationStepView(onContinue: NoAction.run)
    }
}
