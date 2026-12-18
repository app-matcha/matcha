//
//  View+LocationDeniedAlert.swift
//  Matcha
//

import SwiftUI
import UIKit

extension View {
    /// Explains that location is off, with a way to the app's settings to turn it back on.
    func locationDeniedAlert(isPresented: Binding<Bool>) -> some View {
        alert(
            Text("Location Is Off", comment: "Home: alert title when location access is denied"),
            isPresented: isPresented
        ) {
            Button {
                if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
            } label: {
                Text("Open Settings", comment: "Home: location alert button that opens the app's settings")
            }
            Button(role: .cancel) {
                // A cancel button closes the alert by itself.
            } label: {
                Text("Not Now", comment: "Home: location alert button that closes it")
            }
        } message: {
            Text(
                "Allow location in Settings to see places near you.",
                comment: "Home: location alert message"
            )
        }
    }
}
