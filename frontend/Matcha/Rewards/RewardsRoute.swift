//
//  RewardsRoute.swift
//  Matcha
//

enum RewardsRoute: Identifiable, Hashable {
    case checkIn(Restaurant.ID)
    case writeReview(Restaurant.ID)

    var id: Self { self }

    var accountGate: AccountGate {
        switch self {
        case .checkIn: .checkIn
        case .writeReview: .review
        }
    }
}
