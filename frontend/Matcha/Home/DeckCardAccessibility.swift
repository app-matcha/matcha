//
//  DeckCardAccessibility.swift
//  Matcha
//

import SwiftUI

/// What VoiceOver, Voice Control and Switch Control get for the top card of the Home deck.
struct DeckCardAccessibility: ViewModifier {
    let restaurant: Restaurant
    @Binding var photoIndex: Int
    let focusedCardID: AccessibilityFocusState<Restaurant.ID?>.Binding
    let onSwipe: (SwipeAction) -> Void
    let onOpen: () -> Void

    /// What the card shows, in the order it shows it.
    private var label: String {
        [
            restaurant.name,
            restaurant.cuisineTags.first,
            restaurant.spokenPriceLevel,
            restaurant.closesAt != nil
                ? String(localized: "Open now", comment: "Restaurant meta label: the place is open now")
                : nil,
        ]
        .compactMap(\.self)
        .joined(separator: ", ")
    }

    private var photoPosition: Text {
        guard restaurant.photoCount > 1 else { return Text(verbatim: "") }
        return Text(
            "Photo \(photoIndex + 1) of \(restaurant.photoCount)",
            comment: "Home card: VoiceOver value, which of the card's photos shows"
        )
    }

    func body(content: Content) -> some View {
        content
            .accessibilityLabel(Text(verbatim: label))
            .accessibilityValue(photoPosition)
            .accessibilityActions {
                if restaurant.photoCount > 1 {
                    Button {
                        photoIndex = min(photoIndex + 1, restaurant.photoCount - 1)
                    } label: {
                        Text("Next Photo", comment: "Home card: VoiceOver action that shows the card's next photo")
                    }
                    Button {
                        photoIndex = max(photoIndex - 1, 0)
                    } label: {
                        Text(
                            "Previous Photo",
                            comment: "Home card: VoiceOver action that shows the card's previous photo"
                        )
                    }
                }
            }
            .accessibilityFocused(focusedCardID, equals: restaurant.id)
            .accessibilityAction(named: Text("Like", comment: "Home card: VoiceOver action")) { onSwipe(.like) }
            .accessibilityAction(named: Text("Skip", comment: "Home card: VoiceOver action")) { onSwipe(.skip) }
            .accessibilityAction(named: Text("Save", comment: "Home card: VoiceOver action")) { onSwipe(.save) }
            .accessibilityAction(named: Text("Open", comment: "Home card: VoiceOver action that shows details")) {
                onOpen()
            }
    }
}
