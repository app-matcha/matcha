//
//  LabeledTextField.swift
//  Matcha
//

import SwiftUI

/// A visible label above a 56 pt field. The caller passes the `TextField` or
/// `SecureField`; VoiceOver reads `title` as the field's label.
struct LabeledTextField<Field: View>: View {
    let title: LocalizedStringResource
    var error: LocalizedStringResource?
    var onFocusLost: () -> Void = {}
    @ViewBuilder let field: Field

    @FocusState private var isFocused: Bool
    @ScaledMetric(relativeTo: .body) private var minHeight = 56.0

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.matchaLabel)
                .foregroundStyle(.v2Text)
                .accessibilityHidden(true)
            field
                .font(.matchaBodyStrong)
                .foregroundStyle(.v2Text)
                .focused($isFocused)
                .accessibilityLabel(Text(title))
                .padding(.horizontal, 16)
                .frame(minHeight: minHeight)
                .background(isFocused ? Color.v2Surface : .v2Subtle, in: .rect(cornerRadius: 16))
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(stroke, lineWidth: 2)
                }
            if let error {
                Label {
                    Text(error)
                } icon: {
                    Image(systemName: "exclamationmark.circle.fill")
                }
                .font(.matchaCaption)
                .foregroundStyle(.v2Error)
            }
        }
        .onChange(of: isFocused) { _, focused in
            if !focused { onFocusLost() }
        }
    }

    private var stroke: Color {
        if error != nil { return .v2Error }
        return isFocused ? .v2Sky : .v2Line
    }
}

#Preview {
    @Previewable @State var email = "joana@mail"
    VStack(spacing: 20) {
        LabeledTextField(title: "Email", error: "Couldn’t send the code. Check your email and try again.") {
            TextField("Email", text: $email, prompt: Text(verbatim: "you@example.com"))
        }
        LabeledTextField(title: "First name") {
            TextField("First name", text: .constant(""))
        }
    }
    .padding()
}
