//
//  NotificationsStepView.swift
//  Matcha
//

import SwiftUI

struct NotificationsStepView: View {
    let onClose: () -> Void
    let onContinue: () -> Void
    let onNotNow: () -> Void

    @ScaledMetric(relativeTo: .headline) private var textButtonHeight = 48.0

    var body: some View {
        OnboardingStepLayout(step: 4, contentAlignment: .center, onClose: onClose) {
            VStack(spacing: 16) {
                Image(.spotNotifications)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 200)
                    .accessibilityHidden(true)
                Text("Never miss a perfect match")
                    .font(.matchaTitle)
                    .foregroundStyle(.v2Text)
                Text("A nudge when a new spot that fits your taste opens nearby. At most once a day.")
                    .font(.matchaBody)
                    .foregroundStyle(.v2Text2)
            }
            .multilineTextAlignment(.center)
        } actions: {
            Button("Continue", action: onContinue)
                .buttonStyle(.matchaPrimary)
            Button(action: onNotNow) {
                Text("Not now")
                    .font(.matchaTitleSmall)
                    .foregroundStyle(.v2Text2)
                    .frame(maxWidth: .infinity, minHeight: textButtonHeight)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
    }
}

#Preview {
    NavigationStack {
        NotificationsStepView(onClose: {}, onContinue: {}, onNotNow: {})
    }
}
