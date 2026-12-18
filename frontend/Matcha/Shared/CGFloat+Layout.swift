//
//  CGFloat+Layout.swift
//  Matcha
//

import CoreFoundation

/// The design tokens for space and corner radii. Views take every padding, stack spacing and corner radius from here,
/// so the app keeps one rhythm; SwiftLint rejects a number written in their place.
///
/// The spacing scale counts in quarters of 16 pt: `space100` is 4 pt and `space400` is 16 pt.
extension CGFloat {
    /// The gap between a screen's content and the left and right edges, on every tab, screen and sheet.
    static let screenMargin: CGFloat = .space400

    static let space050: CGFloat = 2
    static let space100: CGFloat = 4
    static let space150: CGFloat = 6
    static let space200: CGFloat = 8
    static let space300: CGFloat = 12
    static let space400: CGFloat = 16
    static let space500: CGFloat = 20
    static let space600: CGFloat = 24
    static let space800: CGFloat = 32
    static let space1000: CGFloat = 40
    static let space1200: CGFloat = 48

    /// A hairline mark, such as a callout's pointer.
    static let radius050: CGFloat = 2
    /// Chips, small thumbnails and search fields.
    static let radius300: CGFloat = 12
    /// Text fields, buttons and cards.
    static let radius400: CGFloat = 16
    /// Large cards and sheets.
    static let radius500: CGFloat = 20
    /// Hero cards and the share card.
    static let radius600: CGFloat = 24

    /// The smallest a control can be and still be easy to tap, from Apple's Human Interface Guidelines.
    static let minimumTapTarget: CGFloat = 44
}
