//
//  OnboardingView.swift
//  Matcha
//

import SwiftUI

struct OnboardingView: View {
    @Binding var hasCompletedOnboarding: Bool
    @State private var viewModel = OnboardingViewModel()

    var body: some View {
        NavigationStack(path: $viewModel.path) {
            WelcomeView(onGetStarted: viewModel.getStarted, onSignIn: viewModel.showSignIn)
                .navigationDestination(for: OnboardingRoute.self) { route in
                    switch route {
                    case .name:
                        NameStepView(onClose: viewModel.close, onContinue: viewModel.continueFromName)
                    case .location:
                        LocationStepView(
                            onClose: viewModel.close,
                            onContinue: viewModel.continueFromLocation,
                            onSkip: viewModel.skipLocation
                        )
                    case .craving:
                        CravingStepView(viewModel: viewModel)
                    case .notifications:
                        NotificationsStepView(onClose: viewModel.close) {
                            Task {
                                await viewModel.enableNotifications()
                                finish()
                            }
                        } onNotNow: {
                            viewModel.skipNotifications()
                            finish()
                        }
                    case .continueWithEmail:
                        ContinueWithEmailView(onDone: finish)
                    }
                }
        }
    }

    private func finish() {
        hasCompletedOnboarding = true
    }
}

#Preview {
    OnboardingView(hasCompletedOnboarding: .constant(false))
}
