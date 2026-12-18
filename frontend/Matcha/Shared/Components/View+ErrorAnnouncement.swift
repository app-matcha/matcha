//
//  View+ErrorAnnouncement.swift
//  Matcha
//

import SwiftUI

extension View {
    /// Has VoiceOver read `error` when it appears or changes; an inline error is otherwise silent.
    func announcesError(_ error: LocalizedStringResource?) -> some View {
        onChange(of: error.map { String(localized: $0) }) { _, message in
            if let message {
                AccessibilityNotification.Announcement(message).post()
            }
        }
    }
}
