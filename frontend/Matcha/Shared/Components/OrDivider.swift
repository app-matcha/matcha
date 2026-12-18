//
//  OrDivider.swift
//  Matcha
//

import SwiftUI

struct OrDivider: View {
    var body: some View {
        HStack(spacing: .space300) {
            VStack { Divider() }
            Text("or")
                .font(.matchaLabelSmall)
                .foregroundStyle(.v2Text3)
            VStack { Divider() }
        }
    }
}

#Preview {
    OrDivider()
        .padding()
}
