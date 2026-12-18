//
//  StepIndicator.swift
//  Matcha
//

import SwiftUI

struct StepIndicator: View {
    /// How many segments are filled, 1...count.
    let step: Int
    private let count = 3

    var body: some View {
        HStack(spacing: 6) {
            ForEach(1...count, id: \.self) { index in
                Capsule()
                    .fill(index <= step ? Color.v2Matcha : .v2Line)
                    .frame(height: 6)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Step \(step) of \(count)")
    }
}

#Preview {
    StepIndicator(step: 2)
        .padding()
}
