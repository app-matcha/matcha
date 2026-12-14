//
//  ContactCard.swift
//  Matcha
//

import SwiftUI

struct ContactCard: View {
    let restaurant: Restaurant

    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !restaurant.address.isEmpty {
                LinkRow(systemImage: "mappin.circle.fill", text: Text(verbatim: restaurant.address)) {
                    if let url = restaurant.mapsURL { openURL(url) }
                }
            }
            if !restaurant.address.isEmpty, let phoneURL {
                Divider().overlay(.v2Line)
            }
            if let phoneURL {
                LinkRow(systemImage: "phone.fill", text: Text(verbatim: restaurant.phone)) { openURL(phoneURL) }
            }
        }
        .linkCard()
    }

    private var phoneURL: URL? { Self.phoneURL(restaurant.phone) }

    static func phoneURL(_ phone: String) -> URL? {
        let digits = phone.filter { $0.isNumber || $0 == "+" }
        return digits.isEmpty ? nil : URL(string: "tel:\(digits)")
    }
}

#Preview {
    ContactCard(restaurant: SampleData.restaurants[0])
        .padding()
}
