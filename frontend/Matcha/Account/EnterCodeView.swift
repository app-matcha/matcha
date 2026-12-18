//
//  EnterCodeView.swift
//  Matcha
//

import SwiftUI

/// Checks the code on its 6th digit; "Change" goes back to the email.
struct EnterCodeView: View {
    let onClose: (() -> Void)?
    let onVerified: () -> Void

    @State private var viewModel: EnterCodeViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @ScaledMetric(relativeTo: .body) private var textButtonHeight: CGFloat = .minimumTapTarget

    init(
        request: EmailCodeRequest,
        auth: any Authenticator,
        onClose: (() -> Void)? = nil,
        onVerified: @escaping () -> Void
    ) {
        self.onClose = onClose
        self.onVerified = onVerified
        _viewModel = State(initialValue: EnterCodeViewModel(request: request, auth: auth))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: .space500) {
                heading
                CodeField(code: $viewModel.code, length: EnterCodeViewModel.codeLength, isError: viewModel.isWrongCode)
                if viewModel.isWorking {
                    ProgressView {
                        Text(
                            "Checking the code…",
                            comment: "Enter code: shown under the code boxes while the code is checked"
                        )
                    }
                    .font(.matchaCaption)
                    .foregroundStyle(.v2Text2)
                }
                if viewModel.isWrongCode {
                    FieldError(message: Self.wrongCodeError)
                        .font(.matchaCaption)
                }
                if viewModel.verifyFailed {
                    FieldError(message: Self.verifyFailedError)
                        .font(.matchaCaption)
                }
                ResendCodeRow(availableAt: viewModel.resendAvailableAt) {
                    Task { await viewModel.resend() }
                }
                if viewModel.resendFailed {
                    FieldError(message: Self.resendFailedError)
                        .font(.matchaCaption)
                }
                Text("Can’t find it? Check spam or promotions. The code works for 10 minutes.")
                    .font(.matchaCaption)
                    .foregroundStyle(.v2Text2)
            }
            .padding(.horizontal, .screenMargin)
            .padding(.vertical, .space200)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            Button("Open Mail", action: openMail)
                .buttonStyle(.matchaSecondary)
                .padding(.horizontal, .screenMargin)
                .padding(.vertical)
                .background(.v2Bg)
        }
        .background(.v2Bg)
        .navigationTitle(Text("Enter Code", comment: "Enter code: short screen title in the navigation bar"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let onClose {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close, action: onClose)
                        .tint(.v2Text)
                }
            }
        }
        .announcesError(viewModel.isWrongCode ? Self.wrongCodeError : nil)
        .announcesError(viewModel.verifyFailed ? Self.verifyFailedError : nil)
        .announcesError(viewModel.resendFailed ? Self.resendFailedError : nil)
        .sensoryFeedback(.error, trigger: viewModel.isWrongCode) { _, isWrongCode in isWrongCode }
        .onChange(of: viewModel.code) { _, _ in
            guard viewModel.isComplete else { return }
            Task {
                if await viewModel.verify() { onVerified() }
            }
        }
    }

    @ViewBuilder
    private var heading: some View {
        Text("Check your email")
            .font(.matchaTitle)
            .foregroundStyle(.v2Text)
        VStack(alignment: .leading, spacing: .space100) {
            Text("Enter the 6-digit code we sent to")
                .font(.matchaBody)
                .foregroundStyle(.v2Text2)
            HStack {
                Text(verbatim: viewModel.request.email)
                    .font(.matchaBodyStrong)
                    .foregroundStyle(.v2Text)
                Button {
                    dismiss()
                } label: {
                    Text("Change", comment: "Enter code: button that goes back to edit the email")
                        .frame(minHeight: textButtonHeight)
                        .contentShape(.rect)
                }
                .buttonStyle(.borderless)
                .controlSize(.large)
                .tint(.v2SkyText)
            }
        }
    }

    private static let wrongCodeError = LocalizedStringResource("That code doesn’t match. Check it or get a new one.")
    private static let verifyFailedError = LocalizedStringResource(
        "Couldn’t check the code. Check your connection and try again.",
        comment: "Enter code: error under the code boxes when the code can't be checked"
    )
    private static let resendFailedError = LocalizedStringResource("Couldn’t send a new code. Try again in a moment.")

    private func openMail() {
        guard let url = URL(string: "message://") else { return }
        openURL(url)
    }
}

#if DEBUG
    #Preview {
        NavigationStack {
            EnterCodeView(
                request: EmailCodeRequest(email: "joana@mail.pt", linksGuest: true), auth: SampleAuthenticator(),
                onVerified: NoAction.run
            )
        }
    }
#endif
