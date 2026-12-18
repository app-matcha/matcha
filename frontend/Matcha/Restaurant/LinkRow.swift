//
//  LinkRow.swift
//  Matcha
//

import SwiftUI

struct LinkRow: View {
    let systemImage: String
    let text: Text
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: .space400) {
                Image(systemName: systemImage)
                    .foregroundStyle(.v2Sky)
                    .accessibilityHidden(true)
                text
                    .foregroundStyle(.v2Text)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .font(.matchaBodyStrong)
            .padding(.vertical, .space400)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

extension View {
    func linkCard() -> some View {
        padding(.horizontal, 20)
            .overlay { RoundedRectangle(cornerRadius: .radius500).strokeBorder(.v2Line, lineWidth: 2) }
    }
}
