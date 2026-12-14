//
//  SheetHeader.swift
//  Matcha
//

import SwiftUI

struct SheetHeader: View {
    let title: LocalizedStringResource
    let actionTitle: LocalizedStringResource
    let action: () -> Void

    @ScaledMetric(relativeTo: .headline) private var minHeight = 44.0
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // NOTE: At accessibility sizes the action takes the title's width, so they stack instead.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 16))
        layout {
            Text(title)
                .font(.matchaHeadline)
                .foregroundStyle(.v2Text)
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button(action: action) {
                Text(actionTitle)
                    .font(.matchaTitleSmall)
                    .foregroundStyle(.v2SkyText)
                    .frame(minHeight: minHeight)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
    }
}

#Preview("Light") {
    VStack {
        SheetHeader(title: "Why this match?", actionTitle: "Done") {}
        SheetHeader(title: "Where are you eating?", actionTitle: "Done") {}
    }
    .padding()
    .background(.v2Bg)
}

#Preview("Dark") {
    VStack {
        SheetHeader(title: "Why this match?", actionTitle: "Done") {}
        SheetHeader(title: "Where are you eating?", actionTitle: "Done") {}
    }
    .padding()
    .background(.v2Bg)
    .preferredColorScheme(.dark)
}

#Preview("AX3") {
    SheetHeader(title: "Where are you eating?", actionTitle: "Done") {}
        .padding()
        .background(.v2Bg)
        .dynamicTypeSize(.accessibility3)
}
