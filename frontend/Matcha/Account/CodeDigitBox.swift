//
//  CodeDigitBox.swift
//  Matcha
//

import SwiftUI

struct CodeDigitBox: View {
    let digit: String
    let isActive: Bool
    let isError: Bool

    @ScaledMetric(relativeTo: .title) private var height = 56.0

    var body: some View {
        Text(verbatim: digit)
            .font(.matchaTitle)
            .foregroundStyle(.v2Text)
            .frame(maxWidth: .infinity, minHeight: height)
            .background(isActive ? Color.v2Surface : .v2Subtle, in: .rect(cornerRadius: .radius300))
            .overlay {
                RoundedRectangle(cornerRadius: .radius300)
                    .strokeBorder(stroke, lineWidth: 2)
            }
    }

    private var stroke: Color {
        if isError { return .v2Error }
        return isActive ? .v2Sky : .v2Line
    }
}
