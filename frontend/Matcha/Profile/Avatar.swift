//
//  Avatar.swift
//  Matcha
//

import SwiftUI

struct Avatar: View {
    let name: String
    var photo: Image?

    @ScaledMetric(relativeTo: .title2) private var diameter = 72.0

    private var initials: String {
        let components = (try? PersonNameComponents(name)) ?? PersonNameComponents(givenName: name)
        return components.formatted(.name(style: .abbreviated))
    }

    var body: some View {
        Circle()
            .fill(.v2GrapeTint)
            .overlay {
                if let photo {
                    photo
                        .resizable()
                        .scaledToFill()
                } else {
                    Text(verbatim: initials)
                        .font(.matchaHeadline)
                        .foregroundStyle(.v2GrapeText)
                        .minimumScaleFactor(0.5)
                }
            }
            .frame(width: diameter, height: diameter)
            .clipShape(.circle)
            .accessibilityHidden(true)
    }
}

#Preview("Light") {
    Avatar(name: "Joana Martins")
        .padding()
        .background(.v2Bg)
}

#Preview("Dark") {
    Avatar(name: "Joana Martins")
        .padding()
        .background(.v2Bg)
        .preferredColorScheme(.dark)
}
