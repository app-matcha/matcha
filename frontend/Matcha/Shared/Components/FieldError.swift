//
//  FieldError.swift
//  Matcha
//

import SwiftUI

/// A red error line in a form section's footer.
struct FieldError: View {
    let message: LocalizedStringResource

    var body: some View {
        Label {
            Text(message)
        } icon: {
            Image(systemName: "exclamationmark.circle.fill")
        }
        .foregroundStyle(.v2Error)
    }
}
