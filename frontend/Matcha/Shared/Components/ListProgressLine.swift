//
//  ListProgressLine.swift
//  Matcha
//

import SwiftUI

/// "2 of 5 visited · 16 days left" under a ranked list's title.
struct ListProgressLine: View {
    let progress: ListProgress

    var body: some View {
        if let daysLeft = progress.daysLeft() {
            Text(
                "\(progress.visitedCount) of \(progress.total) visited · \(daysLeft) days left",
                comment: "Ranked list: places visited out of the total, then days until the list ends"
            )
        } else {
            Text(
                "\(progress.visitedCount) of \(progress.total) visited",
                comment: "List badge progress: places visited out of the list's total"
            )
        }
    }
}
