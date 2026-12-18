//
//  CravingStepView.swift
//  Matcha
//

import SwiftUI

struct CravingStepView: View {
    let viewModel: OnboardingViewModel
    let onContinue: () -> Void

    var body: some View {
        OnboardingStepLayout(step: 3) {
            VStack(alignment: .leading, spacing: .space600) {
                VStack(alignment: .leading, spacing: .space150) {
                    Text("What are you craving?")
                        .font(.matchaTitle)
                        .foregroundStyle(.v2Text)
                    Text("Pick a few favourites and we’ll tune your feed.")
                        .font(.matchaBody)
                        .foregroundStyle(.v2Text2)
                }
                VStack(spacing: .space300) {
                    ForEach(CravingOption.allCases, id: \.self) { option in
                        OptionRow(
                            title: option.title,
                            systemImage: option.systemImage,
                            tint: option.tint,
                            isSelected: viewModel.selectedCravings.contains(option)
                        ) {
                            viewModel.toggleCraving(option)
                        }
                    }
                }
            }
        } actions: {
            Button("Continue") {
                viewModel.continueFromCraving()
                onContinue()
            }
            .buttonStyle(.matchaPrimary)
        }
    }
}

#if DEBUG
    #Preview {
        NavigationStack {
            CravingStepView(
                viewModel: OnboardingViewModel(
                    profiles: SampleProfileService(delay: .zero), location: LocationService(defaults: .standard)),
                onContinue: NoAction.run
            )
        }
    }
#endif
