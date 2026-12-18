//
//  AccountPromptSheet.swift
//  Matcha
//

import SwiftUI

/// Asks a guest for an email or Apple. `onAccount` runs once they have an account,
/// so the caller can carry on with the action that asked.
struct AccountPromptSheet: View {
    let gate: AccountGate
    let auth: any Authenticator
    let onAccount: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var isEmailShown = false
    @ScaledMetric(relativeTo: .body) private var textButtonHeight: CGFloat = .minimumTapTarget

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: .space400) {
                    Text(gate.message)
                        .font(.matchaBody)
                        .foregroundStyle(.v2Text2)
                    AccountGateDetails(gate: gate)
                }
                .padding(.horizontal, .screenMargin)
                .padding(.vertical, .space600)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: .space300) {
                    Button("Continue with Email") { isEmailShown = true }
                        .buttonStyle(.matchaPrimary)
                    AppleSignInButton(auth: auth, onSignedIn: onAccount)
                    LegalNotice()
                    Button {
                        dismiss()
                    } label: {
                        Text(gate.dismissTitle)
                            .frame(maxWidth: .infinity, minHeight: textButtonHeight)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.borderless)
                    .controlSize(.large)
                    .tint(.secondary)
                }
                .padding(.horizontal, .screenMargin)
                .padding(.vertical)
                .background(.v2Bg)
            }
            .background(.v2Bg)
            .navigationTitle(Text(gate.title))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .tint(.v2Text)
                }
            }
            .navigationDestination(isPresented: $isEmailShown) {
                ContinueWithEmailView(auth: auth, onClose: { dismiss() }, onDone: onAccount)
            }
        }
        // NOTE: .medium clipped the last benefit row on a 6.3-inch iPhone; larger text scrolls.
        .presentationDetents(isEmailShown ? [.large] : [.fraction(0.65), .large])
    }
}

#if DEBUG
    #Preview {
        Color.clear
            .sheet(isPresented: .constant(true)) {
                AccountPromptSheet(
                    gate: .keepSaves(restaurantName: "Forno da Graça"), auth: SampleAuthenticator(),
                    onAccount: NoAction.run)
            }
    }
#endif
