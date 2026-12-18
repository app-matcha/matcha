//
//  ZoomablePhoto.swift
//  Matcha
//

import SwiftUI

struct ZoomablePhoto<Content: View>: View {
    @Binding var isZoomed: Bool
    @ViewBuilder let content: Content

    @State private var scale: CGFloat = 1
    @State private var settledScale: CGFloat = 1
    @State private var offset = CGSize.zero
    @State private var settledOffset = CGSize.zero

    var body: some View {
        content
            .scaleEffect(scale)
            .offset(offset)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()
            .contentShape(.rect)
            .gesture(
                TapGesture(count: 2)
                    .onEnded {
                        withAnimation(.snappy) {
                            settle(scale: scale > 1 ? 1 : Self.doubleTapScale)
                        }
                    }
            )
            .simultaneousGesture(
                MagnifyGesture()
                    .onChanged { scale = min(max(settledScale * $0.magnification, 1), Self.maxScale) }
                    .onEnded { _ in
                        withAnimation(.snappy) { settle(scale: scale) }
                    }
            )
            // NOTE: only while zoomed, so a horizontal swipe still pages to the next photo.
            .simultaneousGesture(
                DragGesture()
                    .onChanged { value in
                        offset = CGSize(
                            width: settledOffset.width + value.translation.width,
                            height: settledOffset.height + value.translation.height
                        )
                    }
                    .onEnded { _ in settledOffset = offset },
                including: isZoomedHere ? .all : .subviews
            )
    }

    private var isZoomedHere: Bool { settledScale > 1 }

    private static var maxScale: CGFloat { 4 }
    private static var doubleTapScale: CGFloat { 2.5 }

    private func settle(scale newScale: CGFloat) {
        scale = newScale
        settledScale = newScale
        if newScale <= 1 {
            offset = .zero
            settledOffset = .zero
        }
        isZoomed = newScale > 1
    }
}
