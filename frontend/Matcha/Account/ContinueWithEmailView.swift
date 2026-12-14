//
//  ContinueWithEmailView.swift
//  Matcha
//

import SwiftUI

/// Sign-in and sign-up in one step: an email gets a 6-digit code, or Apple in one tap.
/// Lives inside the caller's `NavigationStack` and pushes the code screen onto it.
struct ContinueWithEmailView: View {
    let onDone: () -> Void

    @State private var viewModel = ContinueWithEmailViewModel()
    @State private var codeRequest: EmailCodeRequest?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("What’s your email?")
                    .font(.matchaTitle)
                    .foregroundStyle(.v2Text)
                Text("We’ll send you a 6-digit code. New or returning, it’s the same step. No password to remember.")
                    .font(.matchaBody)
                    .foregroundStyle(.v2Text2)
                LabeledTextField(title: "Email", error: viewModel.error) {
                    TextField("Email", text: $viewModel.email, prompt: Text(String(localized: "you@example.com")))
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.send)
                        .onSubmit(sendCode)
                }
                OrDivider()
                AppleSignInButton(onSignedIn: onDone)
            }
            .padding(.horizontal, .screenMargin)
            .padding(.vertical, 8)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 12) {
                Button("Send code", action: sendCode)
                    .buttonStyle(.matchaPrimary)
                    .disabled(!viewModel.canSend)
                Text("By continuing you agree to our Terms and Privacy Policy.")
                    .font(.matchaCaption)
                    .foregroundStyle(.v2Text2)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, .screenMargin)
            .padding(.vertical)
            .background(.v2Bg)
        }
        .background(.v2Bg)
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(item: $codeRequest) { request in
            EnterCodeView(request: request, onVerified: onDone)
        }
    }

    private func sendCode() {
        guard viewModel.canSend else { return }
        Task {
            codeRequest = await viewModel.sendCode()
        }
    }
}

#Preview {
    NavigationStack {
        ContinueWithEmailView {}
    }
}
