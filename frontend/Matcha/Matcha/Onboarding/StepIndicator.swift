//
//  StepIndicator.swift
//  Matcha
//

import SwiftUI

struct StepIndicator: View {
    /// How many of the 4 segments are filled, 1...4.
    let step: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(1...4, id: \.self) { index in
                Capsule()
                    .fill(index <= step ? Color.v2Matcha : .v2Line)
                    .frame(height: 6)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Step \(step) of 4")
    }
}

#Preview {
    StepIndicator(step: 2)
        .padding()
}
