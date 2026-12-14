//
//  SavedEmptyState.swift
//  Matcha
//

import SwiftUI

struct SavedEmptyState: View {
    @Environment(\.selectedTab) private var selectedTab
    @ScaledMetric(relativeTo: .largeTitle) private var illustrationHeight = 160.0

    var body: some View {
        ContentUnavailableView {
            Image(.spotSavedEmpty)
                .resizable()
                .scaledToFit()
                .frame(maxHeight: illustrationHeight)
                .accessibilityHidden(true)
            Text("Nothing saved yet", comment: "Saved tab empty state: title")
                .font(.matchaHeadline)
                .foregroundStyle(.v2Text)
        } description: {
            Text(
                "Swipe up or tap the bookmark on any place to keep it here for later.",
                comment: "Saved tab empty state: explains how to save a place"
            )
            .font(.matchaBody)
            .foregroundStyle(.v2Text2)
        } actions: {
            Button {
                selectedTab.wrappedValue = .home
            } label: {
                Text("Start swiping", comment: "Saved tab empty state: button that switches to the Home tab")
            }
            .buttonStyle(.matchaPrimary)
            .containerRelativeFrame(.horizontal) { width, _ in width - 2 * .screenMargin }
        }
    }
}

#Preview {
    SavedEmptyState()
}
