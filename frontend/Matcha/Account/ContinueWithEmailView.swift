//
//  ContinueWithEmailView.swift
//  Matcha
//

import SwiftUI

/// Sign-in and sign-up in one step: an email gets a 6-digit code, or Apple in one tap.
/// Lives inside the caller's `NavigationStack` and pushes the code screen onto it.
struct ContinueWithEmailView: View {
    /// Set inside a sheet, where it adds the Close button to this step and the code step.
    var onClose: (() -> Void)?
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
                Button(action: sendCode) {
                    if viewModel.isWorking {
                        Text("Sending…", comment: "Continue with email: Send Code button while the code is sent")
                    } else {
                        Text("Send Code", comment: "Continue with email: primary button that emails a code")
                    }
                }
                .buttonStyle(.matchaPrimary)
                .disabled(viewModel.isWorking)
                LegalNotice()
            }
            .padding(.horizontal, .screenMargin)
            .padding(.vertical)
            .background(.v2Bg)
        }
        .background(.v2Bg)
        .navigationTitle(Text("Email", comment: "Continue with email: short screen title in the navigation bar"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let onClose {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close, action: onClose)
                        .tint(.v2Text)
                }
            }
        }
        .announcesError(viewModel.error)
        .navigationDestination(item: $codeRequest) { request in
            EnterCodeView(request: request, onClose: onClose, onVerified: onDone)
        }
    }

    private func sendCode() {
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
