//
//  RibbonShape.swift
//  Matcha
//

import SwiftUI

/// A banner with a notch cut into either end.
nonisolated struct RibbonShape: Shape {
    var notch = 14.0
    var leadingNotch = true
    var trailingNotch = true

    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            if trailingNotch {
                path.addLine(to: CGPoint(x: rect.maxX - notch, y: rect.midY))
            }
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            if leadingNotch {
                path.addLine(to: CGPoint(x: rect.minX + notch, y: rect.midY))
            }
            path.closeSubpath()
        }
    }
}
