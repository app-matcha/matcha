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

    @ScaledMetric(relativeTo: .body) private var minHeight: CGFloat = .minimumTapTarget

    var body: some View {
        HStack(spacing: .space400) {
            Text(message)
                .font(.matchaBodyStrong)
                .foregroundStyle(.v2Bg)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let actionTitle, let action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(.matchaBodyStrong)
                        .frame(minHeight: minHeight)
                        .contentShape(.rect)
                }
                .buttonStyle(.borderless)
                .tint(.v2ToastAction)
            }
        }
        .padding(.horizontal, .space400)
        .padding(.vertical, .space200)
        .frame(minHeight: minHeight)
        .background(.v2Text, in: .rect(cornerRadius: .radius400))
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
        ToastView(message: "Saved for later", actionTitle: "Undo", action: NoAction.run)
        ToastView(message: "Saved changes")
    }
    .padding()
    .background(.v2Bg)
}

#Preview("Dark") {
    VStack {
        ToastView(message: "Saved for later", actionTitle: "Undo", action: NoAction.run)
        ToastView(message: "Saved changes")
    }
    .padding()
    .background(.v2Bg)
    .preferredColorScheme(.dark)
}

#Preview("AX3") {
    ToastView(message: "Saved for later", actionTitle: "Undo", action: NoAction.run)
        .padding()
        .background(.v2Bg)
        .dynamicTypeSize(.accessibility3)
}
