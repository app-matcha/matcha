//
//  OnboardingStepLayout.swift
//  Matcha
//

import SwiftUI

/// The shell of a numbered onboarding step: a close button and step bar on
/// top, scrolling content, and the actions pinned above the home indicator.
struct OnboardingStepLayout<Content: View, Actions: View>: View {
    let step: Int
    var contentAlignment: UnitPoint = .top
    let onClose: () -> Void
    @ViewBuilder let content: Content
    @ViewBuilder let actions: Actions

    var body: some View {
        ScrollView {
            content
                .padding(.horizontal, .screenMargin)
                .padding(.vertical)
                .frame(maxWidth: .infinity)
        }
        .defaultScrollAnchor(contentAlignment, for: .alignment)
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 12) {
                actions
            }
            .padding(.horizontal, .screenMargin)
            .padding(.vertical)
            .background(.v2Bg)
        }
        .background(.v2Bg)
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Close", systemImage: "xmark", action: onClose)
            }
            ToolbarItem(placement: .principal) {
                StepIndicator(step: step)
                    .frame(width: 240)
            }
        }
    }
}
