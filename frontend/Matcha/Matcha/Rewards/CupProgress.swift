//
//  CupProgress.swift
//  Matcha
//

import SwiftUI

struct CupProgress: View {
    let filled: Int
    let total: Int

    var body: some View {
        HStack {
            ForEach(0..<total, id: \.self) { index in
                Image(systemName: "cup.and.saucer.fill")
                    .foregroundStyle(index < filled ? Color.v2Matcha : Color.v2Line)
                    .frame(maxWidth: .infinity)
            }
        }
        .font(.matchaHeadline)
        // NOTE: The label carries the count, so the cups stop growing at XXXL to keep five in a row.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("\(filled) of \(total) cups filled", comment: "Rewards: tea cup progress"))
    }
}

#Preview("Light") {
    CupProgress(filled: 3, total: 5)
        .padding()
        .background(.v2Bg)
}

#Preview("Dark") {
    CupProgress(filled: 3, total: 5)
        .padding()
        .background(.v2Bg)
        .preferredColorScheme(.dark)
}
