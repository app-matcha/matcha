//
//  PhotoTapZones.swift
//  Matcha
//

import SwiftUI

struct PhotoTapZones: View {
    @Binding var index: Int
    let count: Int

    var body: some View {
        HStack(spacing: 0) {
            zone { index = max(index - 1, 0) }
            Color.clear
                .allowsHitTesting(false)
            zone { index = min(index + 1, count - 1) }
        }
        .accessibilityHidden(true)
    }

    private func zone(_ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Color.clear
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}
