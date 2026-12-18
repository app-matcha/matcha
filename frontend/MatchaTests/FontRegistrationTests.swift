//
//  FontRegistrationTests.swift
//  MatchaTests
//

import CoreText
import Foundation
import SwiftUI
import Testing

@testable import Matcha

struct FontRegistrationTests {
    // NOTE: on the main actor, because resolving fonts in parallel crashes in SwiftUI's font cache.
    @MainActor
    @Test(arguments: [(Font.matchaTitle, 900.0), (.matchaKicker, 900), (.matchaBodyStrong, 800), (.matchaBody, 700)])
    func styleResolvesToItsDesignWeight(font: Font, weight: Double) {
        let resolved = font.resolve(in: EnvironmentValues().fontResolutionContext).ctFont
        let variation = CTFontCopyVariation(resolved) as? [Int: Double]
        // NOTE: 0x77676874 is the OpenType 'wght' axis tag.
        #expect(variation?[0x7767_6874] == weight)
    }

    @Test func nunitoFamilyIsRegistered() {
        let font = CTFontCreateWithName("Nunito" as CFString, 17, nil)
        #expect(CTFontCopyFamilyName(font) as String == "Nunito")
    }

    @Test func infoPlistListsNunito() {
        let fonts = Bundle.main.object(forInfoDictionaryKey: "UIAppFonts") as? [String]
        #expect(fonts?.contains("Nunito-Variable.ttf") == true)
    }
}
