//
//  SectionHeader.swift
//  Matcha
//

import SwiftUI

struct SectionHeader: View {
    let title: LocalizedStringResource
    var trailing: Text?
    var action: (() -> Void)?

    @ScaledMetric(relativeTo: .body) private var minTarget: CGFloat = .minimumTapTarget

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.matchaSection)
                .foregroundStyle(.v2Text)
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let trailing, let action {
                Button(action: action) {
                    HStack(spacing: .space100) {
                        trailing
                        Image(systemName: "chevron.forward")
                            .imageScale(.small)
                            .accessibilityHidden(true)
                    }
                    .font(.matchaBodyStrong)
                    .foregroundStyle(.v2SkyText)
                    .frame(minWidth: minTarget, minHeight: minTarget)
                    .contentShape(.rect)
                }
            } else if let trailing {
                trailing
                    .font(.matchaLabel)
                    .foregroundStyle(.v2Text2)
            }
        }
    }
}

#Preview("Light") {
    VStack {
        SectionHeader(title: "Popular dishes")
        SectionHeader(title: "Lisbon passport", trailing: Text("3 / 12"))
    }
    .padding()
    .background(.v2Bg)
}

#Preview("Dark") {
    VStack {
        SectionHeader(title: "Popular dishes")
        SectionHeader(title: "Lisbon passport", trailing: Text("3 / 12"))
    }
    .padding()
    .background(.v2Bg)
    .preferredColorScheme(.dark)
}

#Preview("AX3") {
    SectionHeader(title: "Lisbon passport", trailing: Text("3 / 12"))
        .padding()
        .background(.v2Bg)
        .dynamicTypeSize(.accessibility3)
}
