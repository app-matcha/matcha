//
//  ToastModifier.swift
//  Matcha
//

import SwiftUI

/// Floats a toast over the foot of the view while `item` is set, and clears `item` after `duration`.
struct ToastModifier<Item: Equatable, Toast: View>: ViewModifier {
    @Binding var item: Item?
    let duration: Duration
    let toast: (Item) -> Toast

    func body(content: Content) -> some View {
        content
            // NOTE: an overlay, so showing the toast never resizes what it floats over.
            .overlay(alignment: .bottom) {
                if let item {
                    toast(item)
                        .padding(.horizontal, .screenMargin)
                        .padding(.bottom, .space400)
                        .transition(.opacity)
                }
            }
            .animation(.default, value: item)
            .task(id: item) {
                guard item != nil else { return }
                do {
                    try await Task.sleep(for: duration)
                } catch {
                    return
                }
                item = nil
            }
    }
}

extension View {
    /// Floats a `ToastView` over the foot of the view while `item` is set, and clears `item` after `duration`.
    /// A new item restarts the timer.
    func toast<Item: Equatable, Toast: View>(
        item: Binding<Item?>,
        duration: Duration = .seconds(4),
        @ViewBuilder content: @escaping (Item) -> Toast
    ) -> some View {
        modifier(ToastModifier(item: item, duration: duration, toast: content))
    }

    /// Floats a `ToastView` over the foot of the view while `isPresented`, and hides it after `duration`.
    func toast<Toast: View>(
        isPresented: Binding<Bool>,
        duration: Duration = .seconds(4),
        @ViewBuilder content: @escaping () -> Toast
    ) -> some View {
        toast(
            item: Binding {
                isPresented.wrappedValue ? true : nil
            } set: { item in
                isPresented.wrappedValue = item != nil
            },
            duration: duration
        ) { _ in
            content()
        }
    }
}
