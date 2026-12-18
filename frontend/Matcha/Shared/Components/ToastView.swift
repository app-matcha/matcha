//
//  ToastView.swift
//  Matcha
//

import SwiftUI

/// The caller owns the dismiss timer.
struct ToastView: View {
    let message: LocalizedStringResource
    var actionTitle: LocalizedStringResource?
    var action: (() -> Void)?

    @ScaledMetric(relativeTo: .body) private var minHeight = 44.0

    var body: some View {
        HStack(spacing: 16) {
            Text(message)
                .font(.matchaBodyStrong)
                .foregroundStyle(.v2Bg)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let actionTitle, let action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(.matchaBodyStrong)
                        .foregroundStyle(.v2ToastAction)
                        .frame(minHeight: minHeight)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .frame(minHeight: minHeight)
        .background(.v2Text, in: .rect(cornerRadius: 16))
        .accessibilityElement(children: .combine)
        .accessibilityActions {
            if let actionTitle, let action {
                Button(action: action) { Text(actionTitle) }
            }
        }
        .onAppear {
            AccessibilityNotification.Announcement(String(localized: message)).post()
        }
    }
}

#Preview("Light") {
    VStack {
        ToastView(message: "Saved for later", actionTitle: "Undo") {}
        ToastView(message: "Saved changes")
    }
    .padding()
    .background(.v2Bg)
}

#Preview("Dark") {
    VStack {
        ToastView(message: "Saved for later", actionTitle: "Undo") {}
        ToastView(message: "Saved changes")
    }
    .padding()
    .background(.v2Bg)
    .preferredColorScheme(.dark)
}

#Preview("AX3") {
    ToastView(message: "Saved for later", actionTitle: "Undo") {}
        .padding()
        .background(.v2Bg)
        .dynamicTypeSize(.accessibility3)
}
