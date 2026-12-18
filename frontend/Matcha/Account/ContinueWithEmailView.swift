//
//  ContinueWithEmailView.swift
//  Matcha
//

import SwiftUI

/// Sign-in and sign-up in one step: an email gets a 6-digit code, or Apple in one tap.
/// Lives inside the caller's `NavigationStack` and pushes the code screen onto it.
struct ContinueWithEmailView: View {
    /// Set inside a sheet, where it adds the Close button to this step and the code step.
    let auth: any Authenticator
    var onClose: (() -> Void)?
    let onDone: () -> Void

    @State private var viewModel: ContinueWithEmailViewModel
    @State private var codeRequest: EmailCodeRequest?

    init(auth: any Authenticator, onClose: (() -> Void)? = nil, onDone: @escaping () -> Void) {
        self.auth = auth
        self.onClose = onClose
        self.onDone = onDone
        _viewModel = State(initialValue: ContinueWithEmailViewModel(auth: auth))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: .space500) {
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
                AppleSignInButton(auth: auth, onSignedIn: onDone)
            }
            .padding(.horizontal, .screenMargin)
            .padding(.vertical, .space200)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: .space300) {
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
            EnterCodeView(request: request, auth: auth, onClose: onClose, onVerified: onDone)
        }
    }

    private func sendCode() {
        Task {
            codeRequest = await viewModel.sendCode()
        }
    }
}

#if DEBUG
    #Preview {
        NavigationStack {
            ContinueWithEmailView(auth: SampleAuthenticator(), onDone: NoAction.run)
        }
    }
#endif
