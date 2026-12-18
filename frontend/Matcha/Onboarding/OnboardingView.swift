//
//  OnboardingView.swift
//  Matcha
//

import SwiftUI

struct OnboardingView: View {
    @Binding var hasCompletedOnboarding: Bool
    let services: AppServices

    @State private var viewModel: OnboardingViewModel

    init(hasCompletedOnboarding: Binding<Bool>, services: AppServices) {
        _hasCompletedOnboarding = hasCompletedOnboarding
        self.services = services
        _viewModel = State(initialValue: OnboardingViewModel(profiles: services.profiles, location: services.location))
    }

    var body: some View {
        NavigationStack(path: $viewModel.path) {
            WelcomeView(onGetStarted: viewModel.getStarted, onSignIn: viewModel.showSignIn)
                .navigationDestination(for: OnboardingRoute.self) { route in
                    switch route {
                    case .name:
                        NameStepView(onContinue: viewModel.continueFromName)
                    case .location:
                        LocationStepView(onContinue: viewModel.continueFromLocation)
                    case .craving:
                        CravingStepView(viewModel: viewModel, onContinue: finish)
                    case .continueWithEmail:
                        ContinueWithEmailView(auth: services.auth, onDone: finish)
                    }
                }
        }
    }

    private func finish() {
        hasCompletedOnboarding = true
    }
}

#if DEBUG
    #Preview {
        OnboardingView(hasCompletedOnboarding: .constant(false), services: .sample())
    }
#endif
