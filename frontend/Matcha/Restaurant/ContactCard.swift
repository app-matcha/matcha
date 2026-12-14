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
                Row(systemImage: "mappin.circle.fill", text: restaurant.address) {
                    if let url = restaurant.mapsURL { openURL(url) }
                }
            }
            if !restaurant.address.isEmpty, let phoneURL {
                Divider().overlay(.v2Line)
            }
            if let phoneURL {
                Row(systemImage: "phone.fill", text: restaurant.phone) { openURL(phoneURL) }
            }
        }
        .padding(.horizontal, 20)
        .overlay { RoundedRectangle(cornerRadius: 20).strokeBorder(.v2Line, lineWidth: 2) }
    }

    private var phoneURL: URL? {
        let digits = restaurant.phone.filter { $0.isNumber || $0 == "+" }
        return digits.isEmpty ? nil : URL(string: "tel:\(digits)")
    }

    private struct Row: View {
        let systemImage: String
        let text: String
        let action: () -> Void

        var body: some View {
            Button(action: action) {
                HStack(spacing: 16) {
                    Image(systemName: systemImage)
                        .foregroundStyle(.v2Sky)
                        .accessibilityHidden(true)
                    Text(verbatim: text)
                        .foregroundStyle(.v2Text)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .font(.matchaBodyStrong)
                .padding(.vertical, 18)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
    }
}

#Preview {
    ContactCard(restaurant: SampleData.restaurants[0])
        .padding()
}
