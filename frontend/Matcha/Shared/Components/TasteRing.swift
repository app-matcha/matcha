//
//  TasteRing.swift
//  Matcha
//

import SwiftUI

struct TasteRing: View {
    enum Size {
        case large, small
    }

    let percent: Int
    let size: Size

    @ScaledMetric(relativeTo: .title) private var largeDiameter = 96.0
    @ScaledMetric(relativeTo: .body) private var smallDiameter = 44.0

    private var diameter: Double { size == .large ? largeDiameter : smallDiameter }
    private var strokeWidth: Double { size == .large ? 10 : 5 }

    var body: some View {
        ZStack {
            Circle()
                .stroke(.v2Line, lineWidth: strokeWidth)
            Circle()
                .trim(from: 0, to: Double(percent) / 100)
                .stroke(.v2Matcha, style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            switch size {
            case .large:
                VStack {
                    Text(Double(percent) / 100, format: .percent)
                        .font(.matchaHeadline)
                        .foregroundStyle(.v2Text)
                    Text("your taste")
                        .font(.matchaCaption)
                        .foregroundStyle(.v2Text2)
                }
                .minimumScaleFactor(0.5)
                .padding(strokeWidth * 2)
            case .small:
                Image(systemName: "star.fill")
                    .font(.matchaLabelSmall)
                    .foregroundStyle(.v2Butter)
            }
        }
        .frame(width: diameter, height: diameter)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(percent) percent match")
    }
}

#Preview("Light") {
    HStack {
        TasteRing(percent: 93, size: .large)
        TasteRing(percent: 93, size: .small)
    }
    .padding()
    .background(.v2Bg)
}

#Preview("Dark") {
    HStack {
        TasteRing(percent: 93, size: .large)
        TasteRing(percent: 93, size: .small)
    }
    .padding()
    .background(.v2Bg)
    .preferredColorScheme(.dark)
}

#Preview("AX3") {
    HStack {
        TasteRing(percent: 93, size: .large)
        TasteRing(percent: 93, size: .small)
    }
    .padding()
    .background(.v2Bg)
    .dynamicTypeSize(.accessibility3)
}
