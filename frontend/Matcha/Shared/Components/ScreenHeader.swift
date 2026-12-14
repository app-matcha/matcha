//
//  ScreenHeader.swift
//  Matcha
//

import SwiftUI

/// The title row at the top of the Saved, Rewards and Profile tabs. It has the same height and insets with or
/// without a trailing control.
struct ScreenHeader<Trailing: View>: View {
    let title: LocalizedStringResource
    @ViewBuilder var trailing: Trailing

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // NOTE: At accessibility sizes a trailing control leaves too little width, so the title would break mid-word.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading))
            : AnyLayout(HStackLayout())
        layout {
            Text(title)
                .font(.matchaTitle)
                .foregroundStyle(.v2Text)
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, alignment: .leading)
            trailing
        }
        .screenHeaderPlacement()
    }
}

extension ScreenHeader where Trailing == EmptyView {
    init(title: LocalizedStringResource) {
        self.init(title: title) { EmptyView() }
    }
}

#Preview("Light") {
    VStack(spacing: 0) {
        ScreenHeader(title: "Saved")
        ScreenHeader(title: "Rewards") { PointsPill(leaves: 320) }
        ScreenHeader(title: "Profile") { Image(systemName: "gearshape") }
    }
    .background(.v2Bg)
}

#Preview("Dark") {
    VStack(spacing: 0) {
        ScreenHeader(title: "Saved")
        ScreenHeader(title: "Rewards") { PointsPill(leaves: 320) }
    }
    .background(.v2Bg)
    .preferredColorScheme(.dark)
}

#Preview("AX3") {
    ScreenHeader(title: "Rewards") { PointsPill(leaves: 1250) }
        .background(.v2Bg)
        .dynamicTypeSize(.accessibility3)
}
