//
//  FlowLayout.swift
//  Matcha
//

import SwiftUI

struct FlowLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrangeSubviews(proposal: proposal, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrangeSubviews(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(
                at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y),
                proposal: .unspecified
            )
        }
    }

    private func arrangeSubviews(
        proposal: ProposedViewSize,
        subviews: Subviews
    ) -> (positions: [CGPoint], size: CGSize) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var cursorX: CGFloat = 0
        var cursorY: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxX: CGFloat = 0

        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            if index > 0 {
                let previous = subviews[index - 1].spacing
                let current = subviews[index].spacing
                let gap = previous.distance(to: current, along: .horizontal)
                if cursorX + gap + size.width > maxWidth {
                    cursorX = 0
                    cursorY += rowHeight + previous.distance(to: current, along: .vertical)
                    rowHeight = 0
                } else {
                    cursorX += gap
                }
            }
            positions.append(CGPoint(x: cursorX, y: cursorY))
            cursorX += size.width
            rowHeight = max(rowHeight, size.height)
            maxX = max(maxX, cursorX)
        }

        return (positions, CGSize(width: maxX, height: cursorY + rowHeight))
    }
}
