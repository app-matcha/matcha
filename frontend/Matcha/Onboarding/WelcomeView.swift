//
//  WelcomeView.swift
//  Matcha
//

import SwiftUI

struct WelcomeView: View {
    let onGetStarted: () -> Void
    let onSignIn: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let actions = VStack(spacing: .space300) {
            Button("Get Started", action: onGetStarted)
                .buttonStyle(.matchaPrimary)
            Button("I Already Have an Account", action: onSignIn)
                .buttonStyle(.matchaSecondary)
        }
        .padding(.horizontal, .screenMargin)
        .padding(.vertical)

        ScrollView {
            VStack(spacing: .space400) {
                Image(.spotWelcome)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 200)
                    .accessibilityHidden(true)
                Text("Swipe to decide where to eat")
                    .font(.matchaTitle)
                    .foregroundStyle(.v2Text)
                Text("Lisbon’s best local spots, one card at a time. Right to like, left to skip, up to save.")
                    .font(.matchaBody)
                    .foregroundStyle(.v2Text2)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, .space800)
            .padding(.vertical)
            .frame(maxWidth: .infinity)

            // NOTE: At accessibility sizes pinned buttons would hide the body, so they scroll with it.
            if dynamicTypeSize.isAccessibilitySize {
                actions
            }
        }
        .defaultScrollAnchor(.center, for: .alignment)
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            if !dynamicTypeSize.isAccessibilitySize {
                actions
                    .background(.v2Bg)
            }
        }
        .background(.v2Bg)
        .toolbarVisibility(.hidden, for: .navigationBar)
    }
}

#Preview {
    NavigationStack {
        WelcomeView(onGetStarted: NoAction.run, onSignIn: NoAction.run)
    }
}
