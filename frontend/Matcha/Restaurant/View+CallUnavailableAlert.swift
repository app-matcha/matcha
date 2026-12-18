//
//  View+CallUnavailableAlert.swift
//  Matcha
//

import SwiftUI
import UIKit

extension View {
    /// Shows the number with a Copy action, for when the device can't place calls (iPad, Mac).
    func callUnavailableAlert(phone: String, isPresented: Binding<Bool>) -> some View {
        alert(
            Text("Calls aren’t available on this device", comment: "Restaurant: alert title when a call can't start"),
            isPresented: isPresented
        ) {
            Button {
                UIPasteboard.general.string = phone
            } label: {
                Text("Copy Number", comment: "Restaurant: copies the restaurant's phone number")
            }
            Button(role: .cancel) {
                // A cancel button closes the alert by itself.
            } label: {
                Text("Not now", comment: "Restaurant: closes the alert shown when a call can't start")
            }
        } message: {
            Text(verbatim: phone)
        }
    }
}
