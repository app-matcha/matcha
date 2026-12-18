//
//  BadgeCoinBack.swift
//  Matcha
//

import SwiftUI

/// The back of a list's coin: engraved gold with the list's name around the rim and a ruby in the middle.
struct BadgeCoinBack: View {
    let engraving: String

    var body: some View {
        Canvas { context, size in
            let unit = min(size.width, size.height) / 160
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let disc = { (radius: Double, shift: Double) in
                Path(
                    ellipseIn: CGRect(
                        x: center.x - radius * unit, y: center.y + (shift - radius) * unit,
                        width: radius * 2 * unit, height: radius * 2 * unit))
            }
            context.fill(
                disc(76, 0),
                with: .radialGradient(
                    Gradient(colors: [
                        Color(red: 0.957, green: 0.824, blue: 0.478),
                        BadgeCoin.gold,
                        Color(red: 0.651, green: 0.455, blue: 0.11),
                    ]),
                    center: CGPoint(x: center.x - 19 * unit, y: center.y - 29 * unit),
                    startRadius: 0,
                    endRadius: 128 * unit
                ))
            context.stroke(disc(70, 0), with: .color(BadgeCoin.goldShadow.opacity(0.35)), lineWidth: unit)
            for radius in stride(from: 62.0, through: 30, by: -8) {
                context.stroke(disc(radius, 0), with: .color(.white.opacity(0.12)), lineWidth: 3 * unit)
            }
            let highlight = CGSize(width: 0.6, height: 0.8)
            engrave(in: &context, center: center, unit: unit, offset: highlight, color: .white.opacity(0.55))
            engrave(in: &context, center: center, unit: unit, offset: .zero, color: Self.engraving.opacity(0.8))
            context.fill(
                Path(
                    ellipseIn: CGRect(
                        x: center.x - 17 * unit, y: center.y - 11 * unit, width: 34 * unit, height: 30 * unit
                    )),
                with: .color(.black.opacity(0.18))
            )
            context.fill(
                disc(16, 0),
                with: .radialGradient(
                    Gradient(colors: [Color(red: 0.949, green: 0.478, blue: 0.604), .v2PrimaryLip]),
                    center: CGPoint(x: center.x - 3 * unit, y: center.y - 5 * unit),
                    startRadius: 0,
                    endRadius: 22 * unit
                ))
            context.stroke(disc(16, 0), with: .color(Color(red: 0.62, green: 0.165, blue: 0.294)), lineWidth: unit)
            context.fill(disc(5, 0), with: .color(BadgeCoin.gold))
            context.stroke(disc(5, 0), with: .color(BadgeCoin.goldShadow), lineWidth: unit)
            context.translateBy(x: center.x - 6 * unit, y: center.y - 7 * unit)
            context.rotate(by: .degrees(-30))
            context.fill(
                Path(ellipseIn: CGRect(x: -6 * unit, y: -3.5 * unit, width: 12 * unit, height: 7 * unit)),
                with: .color(.white.opacity(0.35))
            )
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private static let engraving = Color(red: 0.478, green: 0.314, blue: 0.063)

    /// Spaces the letters evenly around a circle, starting at the left and running clockwise over the top.
    private func engrave(
        in context: inout GraphicsContext, center: CGPoint, unit: Double, offset: CGSize, color: Color
    ) {
        let fontSize = (engraving.count > 44 ? 8 : 9.5) * unit
        let letters = engraving.map { letter in
            context.resolve(
                Text(String(letter)).font(.custom("Nunito", fixedSize: fontSize).weight(.heavy)).foregroundStyle(color)
            )
        }
        let widths = letters.map { $0.measure(in: CGSize(width: 100, height: 100)).width }
        let radius = 55 * unit
        let spacing = (2 * .pi * radius * 336 / 345.6 - widths.reduce(0, +)) / Double(letters.count)
        var distance = 0.0
        for (letter, width) in zip(letters, widths) {
            let angle = .pi + (distance + width / 2) / radius
            var copy = context
            copy.translateBy(
                x: center.x + offset.width * unit + cos(angle) * radius,
                y: center.y + offset.height * unit + sin(angle) * radius
            )
            copy.rotate(by: .radians(angle + .pi / 2))
            copy.draw(letter, at: .zero, anchor: .bottom)
            distance += width + spacing
        }
    }
}

#Preview("Light") {
    BadgeCoinBack(engraving: "MATCHA · TOP 5 ASIAN IN LISBON · DEC 2026 ·")
        .frame(height: 200)
        .padding()
        .background(.v2Bg)
}
