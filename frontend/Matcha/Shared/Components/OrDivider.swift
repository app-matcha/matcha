//
//  OrDivider.swift
//  Matcha
//

import SwiftUI

struct OrDivider: View {
    var body: some View {
        HStack(spacing: 12) {
            Capsule()
                .fill(.v2Line)
                .frame(height: 2)
            Text("or")
                .font(.matchaLabelSmall)
                .foregroundStyle(.v2Text3)
            Capsule()
                .fill(.v2Line)
                .frame(height: 2)
        }
    }
}

#Preview {
    OrDivider()
        .padding()
}
