//
//  ExploreSearchField.swift
//  Matcha
//

import SwiftUI

/// Looks like a search field; tapping it opens search.
struct ExploreSearchField: View {
    let action: () -> Void

    @ScaledMetric(relativeTo: .body) private var height = 48.0

    var body: some View {
        Button(action: action) {
            HStack(spacing: .space200) {
                Image(systemName: "magnifyingglass")
                    .accessibilityHidden(true)
                Text("Search restaurants", comment: "Explore: placeholder of the search field")
                Spacer(minLength: 0)
            }
            .font(.matchaBody)
            .foregroundStyle(.v2Text2)
            .padding(.horizontal, .space300)
            .frame(minHeight: height)
            .background(.v2Surface, in: .rect(cornerRadius: .radius300))
            .overlay { RoundedRectangle(cornerRadius: .radius300).strokeBorder(.v2Line, lineWidth: 2) }
            .contentShape(.rect(cornerRadius: .radius300))
        }
        .buttonStyle(.plain)
    }
}

#Preview("Light") {
    ExploreSearchField(action: NoAction.run)
        .padding()
        .background(.v2Bg)
}

#Preview("Dark") {
    ExploreSearchField(action: NoAction.run)
        .padding()
        .background(.v2Bg)
        .preferredColorScheme(.dark)
}
