//
//  StepIndicator.swift
//  Matcha
//

import SwiftUI

struct StepIndicator: View {
    /// The current step, 1...count.
    let step: Int
    private let count = 3

    var body: some View {
        ProgressView(value: Double(step), total: Double(count))
            .tint(.v2Matcha)
            .accessibilityElement()
            .accessibilityLabel("Step \(step) of \(count)")
    }
}

#Preview {
    StepIndicator(step: 2)
        .padding()
}
