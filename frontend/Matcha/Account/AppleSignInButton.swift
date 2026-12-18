//
//  AppleSignInButton.swift
//  Matcha
//

import AuthenticationServices
import SwiftUI

struct AppleSignInButton: View {
    let onSignedIn: () -> Void

    @State private var viewModel: AppleSignInViewModel
    @Environment(\.colorScheme) private var colorScheme
    @ScaledMetric(relativeTo: .headline) private var height = 56.0

    init(auth: any Authenticator, onSignedIn: @escaping () -> Void) {
        self.onSignedIn = onSignedIn
        _viewModel = State(initialValue: AppleSignInViewModel(auth: auth))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: .space150) {
            SignInWithAppleButton(.continue, onRequest: viewModel.prepare) { result in
                Task {
                    if await viewModel.complete(result) { onSignedIn() }
                }
            }
            .signInWithAppleButtonStyle(colorScheme == .dark ? .white : .black)
            .frame(height: height)
            .clipShape(.rect(cornerRadius: .radius400))
            .disabled(viewModel.isWorking)
            .overlay {
                if viewModel.isWorking {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.v2Bg.opacity(0.6), in: .rect(cornerRadius: .radius400))
                }
            }
            if let error = viewModel.error {
                Label {
                    Text(error)
                } icon: {
                    Image(systemName: "exclamationmark.circle.fill")
                }
                .font(.matchaCaption)
                .foregroundStyle(.v2Error)
            }
        }
        .announcesError(viewModel.error)
    }
}

#if DEBUG
    #Preview {
        AppleSignInButton(auth: SampleAuthenticator(), onSignedIn: NoAction.run)
            .padding()
    }
#endif
