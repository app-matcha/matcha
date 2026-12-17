//
//  VisitedChip.swift
//  Matcha
//

import SwiftUI

/// Marks a place on a list the user has been to.
struct VisitedChip: View {
    var body: some View {
        Label {
            Text("Visited", comment: "List page: chip on the photo of a place the user has been to")
        } icon: {
            Image(systemName: "checkmark")
        }
        .font(.matchaCaption)
        .foregroundStyle(.white)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(.black.opacity(0.55), in: .capsule)
        .padding(10)
    }
}
