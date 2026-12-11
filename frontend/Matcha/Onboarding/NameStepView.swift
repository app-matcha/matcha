//
//  NameStepView.swift
//  Matcha
//

import SwiftUI

struct NameStepView: View {
    let onClose: () -> Void
    let onContinue: (String) -> Void

    @AppStorage(Constants.firstNameKey) private var firstName = ""

    var body: some View {
        OnboardingStepLayout(step: 1, onClose: onClose) {
            VStack(alignment: .leading, spacing: 20) {
                Text("What should we call you?")
                    .font(.matchaTitle)
                    .foregroundStyle(.v2Text)
                Text("Just a first name. No account or password needed to start swiping.")
                    .font(.matchaBody)
                    .foregroundStyle(.v2Text2)
                LabeledTextField(title: "First name") {
                    TextField(
                        "First name",
                        text: $firstName,
                        prompt: Text("Joana", comment: "Name step: example first name")
                    )
                        .textContentType(.givenName)
                        .submitLabel(.continue)
                        .onSubmit(continueIfNamed)
                }
                Label("Stays on this phone until you make an account.", systemImage: "lock.fill")
                    .font(.matchaCaption)
                    .foregroundStyle(.v2Text2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } actions: {
            Button("Continue", action: continueIfNamed)
                .buttonStyle(.matchaPrimary)
                .disabled(trimmedName.isEmpty)
        }
    }

    private var trimmedName: String {
        firstName.trimmingCharacters(in: .whitespaces)
    }

    private func continueIfNamed() {
        guard !trimmedName.isEmpty else { return }
        firstName = trimmedName
        onContinue(trimmedName)
    }
}

#Preview {
    NavigationStack {
        NameStepView(onClose: {}, onContinue: { _ in })
    }
}
