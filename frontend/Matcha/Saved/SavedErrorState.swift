//
//  SavedErrorState.swift
//  Matcha
//

import SwiftUI

struct SavedErrorState: View {
    let retry: () -> Void

    @ScaledMetric(relativeTo: .largeTitle) private var illustrationHeight = 160.0

    var body: some View {
        ContentUnavailableView {
            Image(.spotError)
                .resizable()
                .scaledToFit()
                .frame(maxHeight: illustrationHeight)
                .accessibilityHidden(true)
            Text(
                "Couldn’t load your saved places",
                comment: "Saved tab error state: title when saved places fail to load"
            )
            .font(.matchaHeadline)
            .foregroundStyle(.v2Text)
        } description: {
            Text(
                "Check your connection and try again. Your saved places are still saved.",
                comment: "Saved tab error state: message"
            )
            .font(.matchaBody)
            .foregroundStyle(.v2Text2)
        } actions: {
            Button(action: retry) {
                Text("Try again", comment: "Saved tab error state: button that reloads the saved places")
            }
            .buttonStyle(.matchaPrimary)
            .containerRelativeFrame(.horizontal) { width, _ in width - 2 * .screenMargin }
        }
    }
}

#Preview {
    SavedErrorState(retry: NoAction.run)
}
