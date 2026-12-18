//
//  OrderCallout.swift
//  Matcha
//

import SwiftUI

/// The must-try at a place on a list, behind a pink bar, e.g. "Order the carbonara."
struct OrderCallout: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: .space300) {
            RoundedRectangle(cornerRadius: .radius050)
                .fill(.v2Primary)
                .frame(width: 4)
            Text(verbatim: text)
                .font(.matchaBodyStrong)
                .foregroundStyle(.v2Text)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview("Light") {
    OrderCallout(text: "Order the bife à Galeto, and a croquette while you wait.")
        .padding()
        .background(.v2Bg)
}
