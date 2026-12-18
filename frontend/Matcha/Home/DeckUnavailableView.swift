//
//  DeckUnavailableView.swift
//  Matcha
//

import SwiftUI

/// What Home shows in place of the deck when it ran out or failed to load: an illustration, a title, a message and
/// one button.
struct DeckUnavailableView: View {
    let image: ImageResource
    let title: Text
    let message: Text
    let actionTitle: Text
    let action: () -> Void

    @ScaledMetric(relativeTo: .largeTitle) private var illustrationHeight = 180.0

    var body: some View {
        ContentUnavailableView {
            Image(image)
                .resizable()
                .scaledToFit()
                .frame(maxHeight: illustrationHeight)
                .accessibilityHidden(true)
            title
                .font(.matchaHeadline)
                .foregroundStyle(.v2Text)
        } description: {
            message
                .font(.matchaBody)
                .foregroundStyle(.v2Text2)
        } actions: {
            Button(action: action) {
                actionTitle
            }
            .buttonStyle(.matchaPrimary)
            .containerRelativeFrame(.horizontal) { width, _ in width - 2 * .screenMargin }
        }
        .background(.v2Bg)
    }
}

#Preview {
    DeckUnavailableView(
        image: .spotEmpty,
        title: Text(verbatim: "You’ve seen every spot!"),
        message: Text(verbatim: "That’s everything for now."),
        actionTitle: Text(verbatim: "See Saved Places"),
        action: NoAction.run
    )
}
