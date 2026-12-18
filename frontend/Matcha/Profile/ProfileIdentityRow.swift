//
//  ProfileIdentityRow.swift
//  Matcha
//

import SwiftUI

struct ProfileIdentityRow: View {
    let name: String
    let isGuest: Bool
    let memberSinceYear: Int

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        layout {
            Avatar(name: name)
            VStack(alignment: .leading, spacing: .space100) {
                Text(verbatim: name)
                    .font(.matchaHeadline)
                    .foregroundStyle(.v2Text)
                if isGuest {
                    Text("Guest · on this phone only", comment: "Profile: subtitle under a guest's name")
                        .font(.matchaBody)
                        .foregroundStyle(.v2Text2)
                } else {
                    Text(
                        "Eating Lisbon since \(memberSinceYear, format: .number.grouping(.never))",
                        comment: "Profile: subtitle under the name; the value is the year the user joined"
                    )
                    .font(.matchaBody)
                    .foregroundStyle(.v2Text2)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var layout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: .space400))
            : AnyLayout(HStackLayout(spacing: .space400))
    }
}

#Preview("Light") {
    ProfileIdentityRow(name: "Joana Martins", isGuest: false, memberSinceYear: 2025)
        .padding(.space600)
        .background(.v2Bg)
}

#Preview("Guest, AX3") {
    ProfileIdentityRow(name: "Rita", isGuest: true, memberSinceYear: 2026)
        .padding(.space600)
        .background(.v2Bg)
        .dynamicTypeSize(.accessibility3)
}
