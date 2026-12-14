//
//  ScreenHeaderPlacement.swift
//  Matcha
//

import SwiftUI

/// Where a tab's top row sits: Home's bar and the Saved, Rewards and Profile titles share it, so the header stays
/// in place when switching tabs.
struct ScreenHeaderPlacement: ViewModifier {
    @ScaledMetric(relativeTo: .title) private var minHeight = 44.0

    func body(content: Content) -> some View {
        content
            .frame(minHeight: minHeight)
            .padding(.horizontal, .screenMargin)
            .padding(.vertical, 16)
    }
}

extension View {
    func screenHeaderPlacement() -> some View {
        modifier(ScreenHeaderPlacement())
    }
}
