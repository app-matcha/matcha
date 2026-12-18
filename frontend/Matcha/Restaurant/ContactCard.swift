//
//  ContactCard.swift
//  Matcha
//

import SwiftUI
import UIKit

struct ContactCard: View {
    let restaurant: Restaurant

    @Environment(\.openURL) private var openURL
    @State private var isCallUnavailable = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !restaurant.address.isEmpty {
                LinkRow(systemImage: "mappin.circle.fill", text: Text(verbatim: restaurant.address)) {
                    if let url = restaurant.appleMapsURL { openURL(url) }
                }
                .accessibilityHint(Text("Opens in Maps", comment: "Restaurant: VoiceOver hint on the address"))
                .contextMenu {
                    Button(
                        String(localized: "Copy Address", comment: "Restaurant: copies the restaurant's address"),
                        systemImage: "doc.on.doc"
                    ) {
                        UIPasteboard.general.string = restaurant.address
                    }
                    if let url = restaurant.googleMapsURL {
                        Button(
                            String(
                                localized: "Open in Google Maps",
                                comment: "Restaurant: shows the address in Google Maps"
                            ),
                            systemImage: "map"
                        ) {
                            openURL(url)
                        }
                    }
                }
            }
            if !restaurant.address.isEmpty, phoneURL != nil {
                Divider().overlay(.v2Line)
            }
            if let phoneURL {
                LinkRow(systemImage: "phone.fill", text: Text(verbatim: restaurant.phone)) {
                    openURL(phoneURL) { accepted in isCallUnavailable = !accepted }
                }
                .accessibilityHint(
                    Text(
                        "Calls the restaurant",
                        comment: "Restaurant: VoiceOver hint on the phone number"
                    )
                )
                .contextMenu {
                    Button(
                        String(localized: "Copy Number", comment: "Restaurant: copies the restaurant's phone number"),
                        systemImage: "doc.on.doc"
                    ) {
                        UIPasteboard.general.string = restaurant.phone
                    }
                }
            }
        }
        .linkCard()
        .callUnavailableAlert(phone: restaurant.phone, isPresented: $isCallUnavailable)
    }

    private var phoneURL: URL? { Self.phoneURL(restaurant.phone) }

    static func phoneURL(_ phone: String) -> URL? {
        let digits = phone.filter { $0.isNumber || $0 == "+" }
        return digits.isEmpty ? nil : URL(string: "tel:\(digits)")
    }
}

#if DEBUG
    #Preview {
        ContactCard(restaurant: SampleData.restaurants[0])
            .padding()
    }
#endif
