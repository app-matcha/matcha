//
//  LegalNotice.swift
//  Matcha
//

import SwiftUI

/// The line under a sign-in action, with links to the Terms and the Privacy Policy.
struct LegalNotice: View {
    var body: some View {
        Text(
            "By continuing you agree to our [Terms](matcha://terms) and [Privacy Policy](matcha://privacy).",
            comment: "Sign-in: line under the sign-in buttons; keep both links and their matcha:// addresses"
        )
        .font(.matchaCaption)
        .foregroundStyle(.v2Text2)
        .tint(.v2SkyText)
        .multilineTextAlignment(.center)
        // NOTE: the matcha:// links are resolved here so the addresses live in Constants, not in each translation.
        .environment(
            \.openURL,
            OpenURLAction { url in
                let page = url.host() == "terms" ? Constants.termsURL : Constants.privacyPolicyURL
                guard let pageURL = URL(string: page) else { return .discarded }
                return .systemAction(pageURL)
            })
    }
}

#Preview {
    LegalNotice()
        .padding()
        .background(.v2Bg)
}
