//
//  CodeField.swift
//  Matcha
//

import SwiftUI

/// Six digit boxes over one invisible text field, so the keyboard, paste and
/// one-time-code autofill all work, and VoiceOver reads a single "Code" field.
struct CodeField: View {
    @Binding var code: String
    let length: Int
    let isError: Bool

    @FocusState private var isFocused: Bool

    var body: some View {
        ZStack {
            TextField("Code", text: $code)
                .textContentType(.oneTimeCode)
                .keyboardType(.numberPad)
                .foregroundStyle(.clear)
                .tint(.clear)
                .focused($isFocused)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            HStack(spacing: .space200) {
                ForEach(0..<length, id: \.self) { index in
                    CodeDigitBox(
                        digit: digit(at: index),
                        isActive: isFocused && index == min(code.count, length - 1),
                        isError: isError
                    )
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
        .onAppear { isFocused = true }
    }

    private func digit(at index: Int) -> String {
        guard index < code.count else { return "" }
        return String(code[code.index(code.startIndex, offsetBy: index)])
    }
}

#Preview {
    @Previewable @State var code = "482"
    CodeField(code: $code, length: 6, isError: false)
        .padding()
}
