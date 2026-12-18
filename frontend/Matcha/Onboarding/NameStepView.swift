//
//  NameStepView.swift
//  Matcha
//

import SwiftUI

struct NameStepView: View {
    let onContinue: (String) -> Void

    @AppStorage(Constants.firstNameKey) private var firstName = ""
    @State private var error: LocalizedStringResource?

    var body: some View {
        OnboardingStepLayout(step: 1) {
            VStack(alignment: .leading, spacing: .space500) {
                Text("What should we call you?")
                    .font(.matchaTitle)
                    .foregroundStyle(.v2Text)
                Text("Just a first name. No account or password needed to start swiping.")
                    .font(.matchaBody)
                    .foregroundStyle(.v2Text2)
                LabeledTextField(title: "First name", error: error) {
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
        }
        .announcesError(error)
    }

    private var trimmedName: String {
        firstName.trimmingCharacters(in: .whitespaces)
    }

    private func continueIfNamed() {
        guard !trimmedName.isEmpty else {
            error = LocalizedStringResource(
                "Add your first name to continue.",
                comment: "Name step: error under the first name field when it is empty"
            )
            return
        }
        error = nil
        firstName = trimmedName
        onContinue(trimmedName)
    }
}

#Preview {
    NavigationStack {
        NameStepView(onContinue: NoAction.run)
    }
}
