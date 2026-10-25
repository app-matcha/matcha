//
//  AppleSignInButton.swift
//  Matcha
//

import AuthenticationServices
import SwiftUI

struct AppleSignInButton: View {
    let onSignedIn: () -> Void

    @State private var viewModel = AppleSignInViewModel()
    @Environment(\.colorScheme) private var colorScheme
    @ScaledMetric(relativeTo: .headline) private var height = 56.0

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            SignInWithAppleButton(.continue, onRequest: viewModel.prepare) { result in
                Task {
                    if await viewModel.complete(result) { onSignedIn() }
                }
            }
            .signInWithAppleButtonStyle(colorScheme == .dark ? .white : .black)
            .frame(height: height)
            .clipShape(.rect(cornerRadius: 16))
            .disabled(viewModel.isWorking)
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
    }
}

#Preview {
    AppleSignInButton {}
        .padding()
}
