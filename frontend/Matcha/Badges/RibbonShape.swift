//
//  RibbonShape.swift
//  Matcha
//

import SwiftUI

/// A banner with a notch cut into each end.
nonisolated struct RibbonShape: Shape {
    var notch = 14.0

    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX - notch, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX + notch, y: rect.midY))
            path.closeSubpath()
        }
    }
}
