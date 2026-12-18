//
//  AccountPromptSheet.swift
//  Matcha
//

import SwiftUI

/// Asks a guest for an email or Apple. `onAccount` runs once they have an account,
/// so the caller can carry on with the action that asked.
struct AccountPromptSheet: View {
    let gate: AccountGate
    let onAccount: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var isEmailShown = false
    @ScaledMetric(relativeTo: .headline) private var textButtonHeight = 44.0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(gate.message)
                        .font(.matchaBody)
                        .foregroundStyle(.v2Text2)
                    AccountGateDetails(gate: gate)
                }
                .padding(.horizontal, .screenMargin)
                .padding(.vertical, 24)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 12) {
                    Button("Continue with Email") { isEmailShown = true }
                        .buttonStyle(.matchaPrimary)
                    AppleSignInButton(onSignedIn: onAccount)
                    LegalNotice()
                    Button {
                        dismiss()
                    } label: {
                        Text(gate.dismissTitle)
                            .font(.matchaLabel)
                            .foregroundStyle(.v2Text2)
                            .frame(maxWidth: .infinity, minHeight: textButtonHeight)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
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
                ContinueWithEmailView(onClose: { dismiss() }, onDone: onAccount)
            }
        }
        // NOTE: .medium clipped the last benefit row on a 6.3-inch iPhone; larger text scrolls.
        .presentationDetents(isEmailShown ? [.large] : [.fraction(0.65), .large])
    }
}

#Preview {
    Color.clear
        .sheet(isPresented: .constant(true)) {
            AccountPromptSheet(gate: .keepSaves(restaurantName: "Forno da Graça")) {}
        }
}
