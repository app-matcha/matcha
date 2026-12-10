//
//  SampleData.swift
//  Matcha
//

import SwiftUI

/// Local sample content copied from the Match Prototype frames; the services read it until a real API exists.
enum SampleData {
    static let restaurants: [Restaurant] = [fornoDaGraca, ramenAlfama, sardinhaFeliz, taberna1910, ramenKoi]

    static let areas: [Area] = [
        Area(id: "principe-real", name: "Príncipe Real", distance: .init(value: 0.2, unit: .kilometers)),
        Area(id: "chiado", name: "Chiado", distance: .init(value: 1.1, unit: .kilometers)),
        Area(id: "alfama", name: "Alfama", distance: .init(value: 2.4, unit: .kilometers)),
        Area(id: "graca", name: "Graça", distance: .init(value: 2.9, unit: .kilometers)),
        Area(id: "cais-do-sodre", name: "Cais do Sodré", distance: .init(value: 1.6, unit: .kilometers))
    ]

    static let defaultAreaID: Area.ID = "principe-real"

    static let savedRestaurantIDs: [Restaurant.ID] = [
        "forno-da-graca", "sardinha-feliz", "ramen-alfama", "taberna-1910", "ramen-koi"
    ]

    static let upcomingBooking = Booking(
        id: UUID(),
        restaurantID: "forno-da-graca",
        date: Calendar.current.date(bySettingHour: 20, minute: 30, second: 0, of: .now) ?? .now,
        people: 2
    )

    static let balance = LeavesBalance(leaves: 1250, cupsThisMonth: 4)

    static let rewardsSummary = RewardsSummary(
        month: .now,
        newPlaces: 3,
        newPlacesGoal: 5,
        goalBonus: 200,
        stamps: [
            PassportStamp(id: "alfama", code: "AL", areaName: "Alfama", tint: .v2Primary, isEarned: true),
            PassportStamp(id: "chiado", code: "CH", areaName: "Chiado", tint: .v2Sky, isEarned: true),
            PassportStamp(
                id: "principe-real", code: "PR", areaName: "Príncipe Real", tint: .v2Tangerine, isEarned: true
            ),
            PassportStamp(id: "belem", code: "?", areaName: "Belém", tint: .v2Line, isEarned: false)
        ],
        stampTotal: 12,
        tasks: [
            RewardTask(
                id: .review,
                title: LocalizedStringResource("Review a place you liked", comment: "Rewards: earn-leaves task title"),
                status: LocalizedStringResource("1 of 2 done", comment: "Rewards: progress of the review task"),
                progress: 0.5,
                leaves: 50,
                isDone: false
            ),
            RewardTask(
                id: .bookWithFriends,
                title: LocalizedStringResource("Book a table with friends", comment: "Rewards: earn-leaves task title"),
                status: LocalizedStringResource("Not started", comment: "Rewards: status of a task with no progress"),
                progress: 0,
                leaves: 100,
                isDone: false
            ),
            RewardTask(
                id: .checkIn,
                title: LocalizedStringResource("Check in at a liked spot", comment: "Rewards: earn-leaves task title"),
                status: LocalizedStringResource("Done this week", comment: "Rewards: status of a finished task"),
                progress: 1,
                leaves: 30,
                isDone: true
            )
        ]
    )
}

// MARK: - Restaurants

extension SampleData {
    private static let pizzaCuisine = LocalizedStringResource(
        "Pizza · Italian", comment: "Restaurant cuisine line: food type · cuisine"
    )
    private static let ramenCuisine = LocalizedStringResource(
        "Ramen · Japanese", comment: "Restaurant cuisine line: food type · cuisine"
    )
    private static let seafoodCuisine = LocalizedStringResource(
        "Seafood · Portuguese", comment: "Restaurant cuisine line: food type · cuisine"
    )
    private static let samePrice = LocalizedStringResource(
        "Same price range as your saves", comment: "Why this match: reason about price"
    )

    private static let fornoDaGraca = Restaurant(
        id: "forno-da-graca",
        name: "Forno da Graça",
        category: .pizza,
        cuisine: pizzaCuisine,
        priceLevel: 2,
        neighbourhood: "Graça",
        rating: 4.7,
        reviewCount: 312,
        distance: .init(value: 0.6, unit: .kilometers),
        closesAt: DateComponents(hour: 23, minute: 0),
        tasteFit: 93,
        isTopRated: true,
        highlight: LocalizedStringResource("You liked 4 pizza spots this month", comment: "Discover card: why it fits"),
        summary: LocalizedStringResource(
            "You liked 3 pizza spots and often save places in Graça.",
            comment: "Restaurant detail: taste match summary"
        ),
        craving: LocalizedStringResource("pizza", comment: "Booked: food word in “Enjoy the …!”, lowercase"),
        matchReasons: [
            MatchReason(
                id: 0,
                kind: .liked,
                text: LocalizedStringResource("You liked 4 pizza spots this month", comment: "Why this match: reason")
            ),
            MatchReason(id: 1, kind: .price, text: samePrice),
            MatchReason(
                id: 2,
                kind: .distance,
                text: LocalizedStringResource("8-minute walk from you", comment: "Why this match: distance reason")
            ),
            MatchReason(
                id: 3,
                kind: .openUntil,
                text: LocalizedStringResource("Open till 23:00 tonight", comment: "Why this match: reason about hours")
            )
        ],
        dishes: [
            Dish(
                id: "margherita",
                name: LocalizedStringResource("Margherita", comment: "Dish name on the restaurant detail"),
                price: 11,
                photo: .photoPizza
            ),
            Dish(
                id: "ramen-bianco",
                name: LocalizedStringResource("Ramen bianco", comment: "Dish name on the restaurant detail"),
                price: 14,
                photo: .photoRamen
            ),
            Dish(
                id: "sardine-pizza",
                name: LocalizedStringResource("Sardine pizza", comment: "Dish name on the restaurant detail"),
                price: 15,
                photo: .photoSardines
            )
        ],
        photos: [.photoPizza, .photoSardines, .photoRamen, .photoPizza, .photoSardines],
        address: "Largo da Graça 12, Lisboa",
        phone: "+351 21 000 0000",
        bookingURL: URL(string: "https://www.thefork.pt")
    )

    private static let ramenAlfama = Restaurant(
        id: "ramen-alfama",
        name: "Ramen Alfama",
        category: .ramen,
        cuisine: ramenCuisine,
        priceLevel: 2,
        neighbourhood: "Alfama",
        rating: 4.6,
        reviewCount: 208,
        distance: .init(value: 0.9, unit: .kilometers),
        closesAt: DateComponents(hour: 23, minute: 0),
        tasteFit: 93,
        isTopRated: false,
        highlight: LocalizedStringResource("You liked 4 ramen spots", comment: "Discover card: why it fits"),
        summary: LocalizedStringResource(
            "You liked 4 ramen spots and often save places in Alfama.",
            comment: "Restaurant detail: taste match summary"
        ),
        craving: LocalizedStringResource("ramen", comment: "Booked: food word in “Enjoy the …!”, lowercase"),
        matchReasons: [
            MatchReason(
                id: 0,
                kind: .liked,
                text: LocalizedStringResource("You liked 4 ramen spots this month", comment: "Why this match: reason")
            ),
            MatchReason(id: 1, kind: .price, text: samePrice),
            MatchReason(
                id: 2,
                kind: .distance,
                text: LocalizedStringResource("12-minute walk from you", comment: "Why this match: distance reason")
            ),
            MatchReason(
                id: 3,
                kind: .dietary,
                text: LocalizedStringResource(
                    "Vegetarian options, like your filters",
                    comment: "Why this match: reason about dietary filters"
                )
            )
        ],
        dishes: [
            Dish(
                id: "tonkotsu",
                name: LocalizedStringResource("Tonkotsu ramen", comment: "Dish name on the restaurant detail"),
                price: 14,
                photo: .photoRamen
            ),
            Dish(
                id: "miso-ramen",
                name: LocalizedStringResource("Miso ramen", comment: "Dish name on the restaurant detail"),
                price: 13,
                photo: .photoRamen
            )
        ],
        photos: [.photoRamen, .photoPizza, .photoSardines],
        address: "Rua de São Miguel 20, Lisboa",
        phone: "+351 21 000 0001"
    )

    private static let sardinhaFeliz = Restaurant(
        id: "sardinha-feliz",
        name: "Sardinha Feliz",
        category: .seafood,
        cuisine: seafoodCuisine,
        priceLevel: 2,
        neighbourhood: "Cais do Sodré",
        rating: 4.5,
        reviewCount: 187,
        distance: .init(value: 1.2, unit: .kilometers),
        closesAt: DateComponents(hour: 22, minute: 30),
        tasteFit: 91,
        isTopRated: false,
        highlight: LocalizedStringResource("You saved 3 seafood spots", comment: "Discover card: why it fits"),
        summary: LocalizedStringResource(
            "You saved 3 seafood spots and often eat near the river.",
            comment: "Restaurant detail: taste match summary"
        ),
        craving: LocalizedStringResource("sardines", comment: "Booked: food word in “Enjoy the …!”, lowercase"),
        matchReasons: [MatchReason(id: 0, kind: .price, text: samePrice)],
        dishes: [
            Dish(
                id: "grilled-sardines",
                name: LocalizedStringResource("Grilled sardines", comment: "Dish name on the restaurant detail"),
                price: 13,
                photo: .photoSardines
            )
        ],
        photos: [.photoSardines, .photoPizza, .photoRamen],
        address: "Rua Nova do Carvalho 8, Lisboa",
        phone: "+351 21 000 0002"
    )

    private static let taberna1910 = Restaurant(
        id: "taberna-1910",
        name: "Taberna 1910",
        category: .seafood,
        cuisine: seafoodCuisine,
        priceLevel: 2,
        neighbourhood: "Chiado",
        rating: 4.4,
        reviewCount: 143,
        distance: .init(value: 1.4, unit: .kilometers),
        closesAt: DateComponents(hour: 0, minute: 0),
        tasteFit: 88,
        isTopRated: false,
        highlight: LocalizedStringResource("Open late, like your saves", comment: "Discover card: why it fits"),
        summary: LocalizedStringResource(
            "You often save late-night places in Chiado.",
            comment: "Restaurant detail: taste match summary"
        ),
        craving: LocalizedStringResource("seafood", comment: "Booked: food word in “Enjoy the …!”, lowercase"),
        matchReasons: [MatchReason(id: 0, kind: .price, text: samePrice)],
        dishes: [
            Dish(
                id: "clams",
                name: LocalizedStringResource("Clams à Bulhão Pato", comment: "Dish name on the restaurant detail"),
                price: 16,
                photo: .photoSardines
            )
        ],
        photos: [.photoSardines, .photoRamen, .photoPizza],
        address: "Rua da Misericórdia 14, Lisboa",
        phone: "+351 21 000 0003"
    )

    private static let ramenKoi = Restaurant(
        id: "ramen-koi",
        name: "Ramen Koi",
        category: .ramen,
        cuisine: ramenCuisine,
        priceLevel: 1,
        neighbourhood: "Arroios",
        rating: 4.3,
        reviewCount: 96,
        distance: .init(value: 2.1, unit: .kilometers),
        closesAt: DateComponents(hour: 22, minute: 0),
        tasteFit: 85,
        isTopRated: false,
        highlight: LocalizedStringResource("Cheap and cosy, like your saves", comment: "Discover card: why it fits"),
        summary: LocalizedStringResource(
            "You liked 4 ramen spots and often pick cheaper places.",
            comment: "Restaurant detail: taste match summary"
        ),
        craving: LocalizedStringResource("ramen", comment: "Booked: food word in “Enjoy the …!”, lowercase"),
        matchReasons: [MatchReason(id: 0, kind: .price, text: samePrice)],
        dishes: [
            Dish(
                id: "shoyu-ramen",
                name: LocalizedStringResource("Shoyu ramen", comment: "Dish name on the restaurant detail"),
                price: 10,
                photo: .photoRamen
            )
        ],
        photos: [.photoRamen, .photoSardines, .photoPizza],
        address: "Rua Morais Soares 30, Lisboa",
        phone: "+351 21 000 0004"
    )
}
