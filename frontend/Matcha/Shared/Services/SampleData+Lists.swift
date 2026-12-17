//
//  SampleData+Lists.swift
//  Matcha
//

import SwiftUI

// NOTE: generated from the dataset repo's lists/*.yaml and maps.csv. Cuisine lines, hot and new picks,
// photos and visits are stand-ins until the lists endpoints and visit confirmation exist.
// swiftlint:disable line_length file_length type_body_length
extension SampleData {
    static let lists: [PlaceList] = [
        top5AsianInLisbon,
        sushiWorthBooking,
        italianDoneRight,
        oldSchoolLisbon,
        petiscosToShare,
        tastingMenusForABigNight,
        caisDoSodre,
        principeRealTableByTable
    ]

    static let hotRestaurantIDs: [Restaurant.ID] = ["mitsu", "lupita", "o-velho-eurico", "corrupio"]
    static let newRestaurantIDs: [Restaurant.ID] = ["entropia", "izakaya", "karater-georgian-bistro"]

    /// Confirmed visits, by days before today.
    static let visitDaysAgo: [Restaurant.ID: Int] = [
        "zhanglala": 30,
        "mercado-oriental": 24,
        "sabores-do-sichuan": 18,
        "benja-cantina": 1,
        "ryoshi": 20,
        "mitsu": 40,
        "attiko-lisbon": 38,
        "satori": 35,
        "izakaya": 33,
        "jncquoi-asia": 31,
        "go-juu": 28,
        "corrupio": 12,
        "lupita": 7,
        "sala-rosa": 5,
        "galeto": 2
    ]

    private static let top5AsianInLisbon = PlaceList(
        id: "top-5-asian-in-lisbon",
        title: "Top 5 Asian in Lisbon",
        kind: .ranked,
        lede: "Five Asian stops, from a bowl of Lanzhou noodles to a whole market.",
        closing: "Visit all five to earn the badge.",
        cover: .photoRamen,
        badge: ListBadge(art: .coinAsian, face: Color(red: 1, green: 0.294, blue: 0.294), lip: Color(red: 0.839, green: 0.192, blue: 0.192)),
        endsAt: Calendar.current.dateInterval(of: .month, for: .now)?.end,
        places: [
            ListPlace(
                restaurantID: "zhanglala",
                name: "Zhanglala",
                cuisine: "Noodles · Chinese",
                priceLevel: nil,
                latitude: 38.771769899999995,
                longitude: -9.0922635,
                tag: nil,
                layout: .lead,
                blurb: "A plain, no-frills Chinese noodle house in Parque das Nações, known for its Lanzhou beef noodle soup with noodles made in house.",
                order: nil,
                photos: [.photoRamen]
            ),
            ListPlace(
                restaurantID: "mercado-oriental",
                name: "Mercado Oriental",
                cuisine: "Food court · Asian",
                priceLevel: nil,
                latitude: nil,
                longitude: nil,
                tag: nil,
                layout: .inset,
                blurb: "Go for the whole thing. An Asian supermarket downstairs, and above it a self-service food court where a handful of stalls, from Thai to Korean, share the same tables.",
                order: "Order the pad thai at Asian Kitchen, then shop downstairs.",
                photos: [.photoRamen]
            ),
            ListPlace(
                restaurantID: "sabores-do-sichuan",
                name: "Sabores do Sichuan",
                cuisine: "Noodles · Sichuan",
                priceLevel: nil,
                latitude: 38.7432418,
                longitude: -9.1396698,
                tag: nil,
                layout: .pair,
                blurb: "A tiny noodle and wonton shop off Avenida de Roma, with a few stools inside and tables on the pavement. Handmade noodles, numbing Sichuan pepper and low prices. No reservations and cash only, so expect a queue.",
                order: nil,
                photos: [.photoRamen, .photoSardines]
            ),
            ListPlace(
                restaurantID: "benja-cantina",
                name: "Benja Cantina",
                cuisine: "Street food · Chinese",
                priceLevel: nil,
                latitude: nil,
                longitude: nil,
                tag: nil,
                layout: .lead,
                blurb: "A tiny, plain Chinese street-food kitchen by Campo Pequeno, with chef Benja at the wok in an open kitchen. Very few seats and it fills fast, so go early.",
                order: "Order the biang biang noodles.",
                photos: [.photoRamen]
            ),
            ListPlace(
                restaurantID: "ryoshi",
                name: "Ryoshi",
                cuisine: "Japanese",
                priceLevel: nil,
                latitude: 38.7089341,
                longitude: -9.14937,
                tag: nil,
                layout: .inset,
                blurb: "Japanese small plates made for sharing, in a dark room with a long counter and loud music. A neon on the wall reads \"Omakase is Dead\". Sushi is a small part of the menu. Dinner only.",
                order: nil,
                photos: [.photoRamen]
            )
        ]
    )

    private static let sushiWorthBooking = PlaceList(
        id: "sushi-worth-booking",
        title: "Sushi worth booking",
        kind: .tagged,
        lede: "Seven Japanese tables in Lisbon, from fourteen seats in Picoas to a twelfth floor with a view.",
        closing: "Booked yet?",
        cover: .photoSardines,
        badge: ListBadge(art: .coinSushi, face: Color(red: 0.11, green: 0.69, blue: 0.965), lip: Color(red: 0.071, green: 0.529, blue: 0.769)),
        endsAt: nil,
        places: [
            ListPlace(
                restaurantID: "ryoshi",
                name: "Ryoshi",
                cuisine: "Japanese",
                priceLevel: nil,
                latitude: 38.7089341,
                longitude: -9.14937,
                tag: "No ceremony",
                layout: .lead,
                blurb: "Japanese small plates made for sharing, in a dark room with a long counter and loud music. A neon on the wall reads \"Omakase is Dead\". Sushi is a small part of the menu. Dinner only.",
                order: nil,
                photos: [.photoRamen]
            ),
            ListPlace(
                restaurantID: "mitsu",
                name: "Mitsu",
                cuisine: "Omakase · Japanese",
                priceLevel: nil,
                latitude: 38.7292154,
                longitude: -9.1481628,
                tag: "Omakase",
                layout: .inset,
                blurb: "Fourteen seats in Picoas, ten of them at the counter, and one omakase menu a night from Tokyo-born chef Shinya Koike. It follows the fish of the day and is not only sushi. Dinner only, in two seatings, and booking is required.",
                order: nil,
                photos: [.photoRamen]
            ),
            ListPlace(
                restaurantID: "attiko-lisbon",
                name: "Attiko",
                cuisine: "Japanese",
                priceLevel: nil,
                latitude: 38.7283215,
                longitude: -9.148507,
                tag: "The view",
                layout: .pair,
                blurb: "A Dubai import on the twelfth floor of the ME Lisbon hotel. Japanese sharing plates, a robata grill and a sushi bar, with a view over the city. Late in the evening it turns into a lounge, with DJs on weekend nights.",
                order: nil,
                photos: [.photoRamen, .photoSardines]
            ),
            ListPlace(
                restaurantID: "satori",
                name: "Satori",
                cuisine: "Sushi · Japanese",
                priceLevel: nil,
                latitude: 38.7474001,
                longitude: -9.141207,
                tag: "Avenida de Roma",
                layout: .lead,
                blurb: "A sushi house on Avenida de Roma from chef Flávio Fukumura, with a few hot dishes. You can order à la carte, take a chef's-choice combination for two or a tasting menu, and there is a set lunch.",
                order: nil,
                photos: [.photoRamen]
            ),
            ListPlace(
                restaurantID: "izakaya",
                name: "Izakaya",
                cuisine: "Izakaya · Japanese",
                priceLevel: nil,
                latitude: 38.7156413,
                longitude: -9.1469674,
                tag: "Japanese tavern",
                layout: .inset,
                blurb: "Tiago Penão's Japanese tavern, first in Cascais and since late 2025 in an old ceramics factory in Príncipe Real. A long counter facing the open kitchen, neon and hip-hop. Grilled skewers, sandos and rice bowls with sake cocktails, not sushi. Loud by design.",
                order: nil,
                photos: [.photoRamen]
            ),
            ListPlace(
                restaurantID: "jncquoi-asia",
                name: "JNcQUOI Asia",
                cuisine: "Asian",
                priceLevel: nil,
                latitude: nil,
                longitude: nil,
                tag: "The big room",
                layout: .pair,
                blurb: "A vast room on Avenida da Liberdade under a golden dragon skeleton. The menu runs from India and Thailand to China and Japan, with a dedicated sushi counter. Expensive.",
                order: nil,
                photos: [.photoRamen, .photoSardines]
            ),
            ListPlace(
                restaurantID: "go-juu",
                name: "Go Juu",
                cuisine: "Sushi · Japanese",
                priceLevel: nil,
                latitude: 38.7358361,
                longitude: -9.1521361,
                tag: "The purist",
                layout: .lead,
                blurb: "A traditional Japanese restaurant and members' club, opened in 2015 as a tribute to sushi master Takashi Yoshitake. Calm and quiet, with a sushi counter. Lunches and Tuesday and Wednesday dinners are open to everyone. Thursday to Saturday dinners go to members first.",
                order: nil,
                photos: [.photoRamen]
            )
        ]
    )

    private static let italianDoneRight = PlaceList(
        id: "italian-done-right",
        title: "Italian done right",
        kind: .tagged,
        lede: "Five Italian tables in Lisbon, each one good at a different thing.",
        closing: "Hungry yet?",
        cover: .photoPizza,
        badge: ListBadge(art: .coinItalian, face: Color(red: 0.345, green: 0.8, blue: 0.008), lip: Color(red: 0.275, green: 0.639, blue: 0.008)),
        endsAt: nil,
        places: [
            ListPlace(
                restaurantID: "davvero-lisboa",
                name: "Davvero",
                cuisine: "Italian",
                priceLevel: nil,
                latitude: 38.725707299999996,
                longitude: -9.1571558,
                tag: "Date night",
                layout: .lead,
                blurb: "The Italian restaurant of the Sublime Lisboa hotel, with its own door on the street. White tablecloths, low light and formal service, and classic Italian cooking from chef Isaac Kumi with pasta made in house. No pizza. It is not cheap.",
                order: nil,
                photos: [.photoPizza]
            ),
            ListPlace(
                restaurantID: "sala-rosa",
                name: "Sala Rosa",
                cuisine: "Pasta · Italian",
                priceLevel: nil,
                latitude: nil,
                longitude: nil,
                tag: "Fresh pasta",
                layout: .inset,
                blurb: "Fewer than twenty seats in Alfama, by candlelight. A short menu: a few plates to share and four or five handmade pastas. Open Wednesday to Sunday, and you should book.",
                order: "Order the carbonara.",
                photos: [.photoPizza]
            ),
            ListPlace(
                restaurantID: "lupita",
                name: "Lupita",
                cuisine: "Pizza",
                priceLevel: nil,
                latitude: nil,
                longitude: nil,
                tag: "Pizza",
                layout: .pair,
                blurb: "Sourdough pizza with toppings you would not expect, eaten by hand in a tiny, packed room with natural wine. Part of the menu is always changing. No reservations: you put your name down at the door and wait, or take it away.",
                order: nil,
                photos: [.photoPizza, .photoSardines]
            ),
            ListPlace(
                restaurantID: "courage-bistro",
                name: "Courage Bistro",
                cuisine: "Italian · Greek",
                priceLevel: nil,
                latitude: 38.7326961,
                longitude: -9.148534,
                tag: "For a date",
                layout: .lead,
                blurb: "Italian and Greek on one menu, side by side: pizzette, fresh pasta, grilled skewers and pita with tzatziki. Dinner only, every day.",
                order: nil,
                photos: [.photoPizza]
            ),
            ListPlace(
                restaurantID: "materia-pizza-e-amore",
                name: "Māteria Pizza & Amore",
                cuisine: "Pizza · Italian",
                priceLevel: nil,
                latitude: nil,
                longitude: nil,
                tag: "Pizza and pasta",
                layout: .inset,
                blurb: "A pizzeria and Italian kitchen in Areeiro. Round pizzas, Roman-style pizza in pala and a stuffed version of it, plus pasta made in house.",
                order: "Order the carbonara and the tiramisù.",
                photos: [.photoPizza]
            )
        ]
    )

    private static let oldSchoolLisbon = PlaceList(
        id: "old-school-lisbon",
        title: "Old-school Lisbon",
        kind: .tagged,
        lede: "Seven places that have been open forever. Everyone from Lisbon knows them, or should.",
        closing: "How many have you been to?",
        cover: .photoSardines,
        badge: ListBadge(art: .coinOldSchool, face: Color(red: 0.169, green: 0.439, blue: 0.788), lip: Color(red: 0.122, green: 0.337, blue: 0.627)),
        endsAt: nil,
        places: [
            ListPlace(
                restaurantID: "galeto",
                name: "Galeto",
                cuisine: "Snack bar · Portuguese",
                priceLevel: nil,
                latitude: 38.735710399999995,
                longitude: -9.144936,
                tag: "Since 1966",
                layout: .lead,
                blurb: "A snack bar from 1966 where you eat at long zigzag counters on swivel chairs. Open every day from 7:30 in the morning until 3:30 at night, closed only on 1 May, with the whole menu served until closing. Prices go up after ten at night.",
                order: "Order the bife à Galeto, and a croquette while you wait.",
                photos: [.photoSardines]
            ),
            ListPlace(
                restaurantID: "solar-dos-presuntos",
                name: "Solar dos Presuntos",
                cuisine: "Portuguese",
                priceLevel: 3,
                latitude: 38.7178208,
                longitude: -9.1416979,
                tag: "Since 1974",
                layout: .inset,
                blurb: "Opened in 1974 by a family from Monção and still run by them. Several floors, a long menu of traditional Portuguese cooking with a lot of shellfish, and walls covered in photos of its guests. Loud and always full, so book.",
                order: nil,
                photos: [.photoSardines]
            ),
            ListPlace(
                restaurantID: "gambrinus",
                name: "Gambrinus",
                cuisine: "Portuguese",
                priceLevel: 3,
                latitude: 38.7153009,
                longitude: -9.1397695,
                tag: "Since 1936",
                layout: .pair,
                blurb: "Open since 1936, in the shape it took in the 1960s: dark wood panelling, white tablecloths and waiters who finish dishes beside your table. Two dining rooms, and a counter with a dozen stools where you can eat something lighter.",
                order: "Order the croquettes at the counter, and the crêpes Suzette, flamed beside the table.",
                photos: [.photoSardines, .photoRamen]
            ),
            ListPlace(
                restaurantID: "adega-da-tia-matilde",
                name: "Adega da Tia Matilde",
                cuisine: "Portuguese",
                priceLevel: nil,
                latitude: 38.7412866,
                longitude: -9.1560646,
                tag: "Since 1926",
                layout: .lead,
                blurb: "A family house that turned one hundred in 2026, now in its third generation. Traditional Portuguese cooking on white tablecloths, under walls of football photos: the late Emílio Andrade, who ran it for decades, was Benfica member number one.",
                order: "Order the cabidela rice or the pataniscas.",
                photos: [.photoSardines]
            ),
            ListPlace(
                restaurantID: "cervejaria-trindade",
                name: "Cervejaria Trindade",
                cuisine: "Beer hall · Portuguese",
                priceLevel: 2,
                latitude: 38.712541,
                longitude: -9.142476,
                tag: "Since 1836",
                layout: .inset,
                blurb: "A beer hall since 1836, the oldest in Lisbon, inside a former convent with tiled walls, vaulted ceilings and a cloister courtyard. Huge and loud. You go for the room first, and for steak and seafood second.",
                order: nil,
                photos: [.photoSardines]
            ),
            ListPlace(
                restaurantID: "snob",
                name: "Snob",
                cuisine: "Bar · Portuguese",
                priceLevel: 2,
                latitude: 38.7152174,
                longitude: -9.1476157,
                tag: "Since 1964",
                layout: .pair,
                blurb: "A bar that serves dinner, open since 1964 and for decades the late-night haunt of Lisbon's journalists. You ring the bell to get in. New owners took over in 2024 and kept the wood panelling, the green leather and the menu. Open until two.",
                order: "Order the bife à Snob, the croquettes and the mango mousse.",
                photos: [.photoSardines, .photoRamen]
            ),
            ListPlace(
                restaurantID: "cafe-de-sao-bento",
                name: "Café de São Bento",
                cuisine: "Steak · Portuguese",
                priceLevel: nil,
                latitude: nil,
                longitude: nil,
                tag: "The steak",
                layout: .lead,
                blurb: "Ring the bell at the closed door by parliament. Inside is a small, dark house in mahogany and red velvet that has served the same steak since 1982.",
                order: "Order the bife à Café de São Bento, in its cream sauce.",
                photos: [.photoSardines]
            )
        ]
    )

    private static let petiscosToShare = PlaceList(
        id: "petiscos-to-share",
        title: "Petiscos to share",
        kind: .tagged,
        lede: "Three places where the right order is a bit of everything for the table.",
        closing: "Who are you bringing?",
        cover: .photoSardines,
        badge: ListBadge(art: .coinPetiscos, face: Color(red: 1, green: 0.588, blue: 0), lip: Color(red: 0.851, green: 0.498, blue: 0)),
        endsAt: nil,
        places: [
            ListPlace(
                restaurantID: "o-velho-eurico",
                name: "O Velho Eurico",
                cuisine: "Petiscos · Portuguese",
                priceLevel: 2,
                latitude: 38.7127355,
                longitude: -9.1353776,
                tag: "Worth the wait",
                layout: .lead,
                blurb: "An old Mouraria tavern reopened by a young team in 2019. Traditional Portuguese plates to share, from a blackboard that keeps changing, in a small and loud room. Tables book out weeks or months ahead, and there is a waiting list at the door every day. The wait can be very long, and it is worth it.",
                order: nil,
                photos: [.photoSardines]
            ),
            ListPlace(
                restaurantID: "corrupio",
                name: "Corrupio",
                cuisine: "Portuguese",
                priceLevel: 2,
                latitude: 38.7078038,
                longitude: -9.1472229,
                tag: "At the counter",
                layout: .inset,
                blurb: "Portuguese cooking brought up to date, eaten mostly at a tiled counter around the kitchen. The menu changes often.",
                order: "Order the oysters.",
                photos: [.photoSardines]
            ),
            ListPlace(
                restaurantID: "faz-frio",
                name: "Faz Frio",
                cuisine: "Portuguese",
                priceLevel: 2,
                latitude: 38.7160092,
                longitude: -9.1469233,
                tag: "Príncipe Real",
                layout: .pair,
                blurb: "One of the oldest houses in Príncipe Real, reopened in 2018 with its tiles and its green wooden booths. Portuguese cooking, with petiscos to share as well as full dishes. Lively, and it keeps tables for walk-ins.",
                order: nil,
                photos: [.photoSardines, .photoRamen]
            )
        ]
    )

    private static let tastingMenusForABigNight = PlaceList(
        id: "tasting-menus-for-a-big-night",
        title: "Tasting menus for a big night",
        kind: .tagged,
        lede: "Four dining rooms for the dinners you plan ahead.",
        closing: "What are you celebrating?",
        cover: .photoPizza,
        badge: ListBadge(art: .coinTasting, face: Color(red: 0.478, green: 0.294, blue: 0.769), lip: Color(red: 0.361, green: 0.212, blue: 0.6)),
        endsAt: nil,
        places: [
            ListPlace(
                restaurantID: "feitoria",
                name: "Feitoria",
                cuisine: "Tasting menu · Portuguese",
                priceLevel: nil,
                latitude: 38.6934397,
                longitude: -9.2104978,
                tag: "In Belém",
                layout: .lead,
                blurb: "One Michelin star at the Altis Belém Hotel, by the river. Chef André Cruz builds his Semente menus on Portuguese produce, in six, seven or eight courses, each with a vegetarian version. Dinner only.",
                order: nil,
                photos: [.photoSardines]
            ),
            ListPlace(
                restaurantID: "cura",
                name: "Cura",
                cuisine: "Tasting menu · Portuguese",
                priceLevel: nil,
                latitude: 38.7255224,
                longitude: -9.155193,
                tag: "Open kitchen",
                layout: .inset,
                blurb: "One Michelin star inside the Four Seasons Hotel Ritz, with its own door on the street. Just 28 seats and an open kitchen, where chef Rodolfo Lavrador reworks Portuguese recipes in two tasting menus. Dinner only.",
                order: nil,
                photos: [.photoSardines]
            ),
            ListPlace(
                restaurantID: "mitsu",
                name: "Mitsu",
                cuisine: "Omakase · Japanese",
                priceLevel: nil,
                latitude: 38.7292154,
                longitude: -9.1481628,
                tag: "Omakase",
                layout: .pair,
                blurb: "Fourteen seats in Picoas, ten of them at the counter, and one omakase menu a night from Tokyo-born chef Shinya Koike. It follows the fish of the day and is not only sushi. Dinner only, in two seatings, and booking is required.",
                order: nil,
                photos: [.photoRamen, .photoSardines]
            ),
            ListPlace(
                restaurantID: "marlene",
                name: "Marlene",
                cuisine: "Tasting menu · Portuguese",
                priceLevel: nil,
                latitude: 38.711552999999995,
                longitude: -9.1241427,
                tag: "By the river",
                layout: .lead,
                blurb: "Chef Marlene Vieira won her Michelin star in 2025. She cooks in an open kitchen ringed by a counter, at the cruise terminal next to Alfama. Two surprise tasting menus, in nine or twelve moments, mostly fish and seafood. Dinner only.",
                order: nil,
                photos: [.photoSardines]
            )
        ]
    )

    private static let caisDoSodre = PlaceList(
        id: "cais-do-sodre",
        title: "Cais do Sodré",
        kind: .tagged,
        lede: "Five tables a few minutes from the market.",
        closing: "Which one first?",
        cover: .photoSardines,
        badge: ListBadge(art: .coinCais, face: Color(red: 0.91, green: 0.251, blue: 0.431), lip: Color(red: 0.745, green: 0.204, blue: 0.353)),
        endsAt: nil,
        places: [
            ListPlace(
                restaurantID: "corrupio",
                name: "Corrupio",
                cuisine: "Portuguese",
                priceLevel: 2,
                latitude: 38.7078038,
                longitude: -9.1472229,
                tag: "Start here",
                layout: .lead,
                blurb: "Portuguese cooking brought up to date, eaten mostly at a tiled counter around the kitchen. The menu changes often.",
                order: "Order the oysters.",
                photos: [.photoSardines]
            ),
            ListPlace(
                restaurantID: "brilhante",
                name: "Brilhante",
                cuisine: "Brasserie",
                priceLevel: nil,
                latitude: nil,
                longitude: nil,
                tag: "Brasserie",
                layout: .inset,
                blurb: "A brasserie opened in 2022 and styled after the old Lisbon cafés, in red velvet, dark wood and brass. The open kitchen sits in the middle with a counter around it. The cooking leans French but is not only French.",
                order: nil,
                photos: [.photoSardines]
            ),
            ListPlace(
                restaurantID: "lupita",
                name: "Lupita",
                cuisine: "Pizza",
                priceLevel: nil,
                latitude: nil,
                longitude: nil,
                tag: "Pizza",
                layout: .pair,
                blurb: "Sourdough pizza with toppings you would not expect, eaten by hand in a tiny, packed room with natural wine. Part of the menu is always changing. No reservations: you put your name down at the door and wait, or take it away.",
                order: nil,
                photos: [.photoPizza, .photoSardines]
            ),
            ListPlace(
                restaurantID: "sala-de-corte",
                name: "Sala de Corte",
                cuisine: "Steakhouse",
                priceLevel: nil,
                latitude: 38.706879,
                longitude: -9.14705,
                tag: "Date night",
                layout: .lead,
                blurb: "A steakhouse that dry-ages its beef on site, with the ageing chamber by the door and a counter facing the open kitchen. The big cuts are sold by weight and made for sharing.",
                order: nil,
                photos: [.photoSardines]
            ),
            ListPlace(
                restaurantID: "ryoshi",
                name: "Ryoshi",
                cuisine: "Japanese",
                priceLevel: nil,
                latitude: 38.7089341,
                longitude: -9.14937,
                tag: "Asian",
                layout: .inset,
                blurb: "Japanese small plates made for sharing, in a dark room with a long counter and loud music. A neon on the wall reads \"Omakase is Dead\". Sushi is a small part of the menu. Dinner only.",
                order: nil,
                photos: [.photoRamen]
            )
        ]
    )

    private static let principeRealTableByTable = PlaceList(
        id: "principe-real-table-by-table",
        title: "Príncipe Real, table by table",
        kind: .tagged,
        lede: "Six places in and around Príncipe Real, one for each kind of night.",
        closing: "Picked one?",
        cover: .photoRamen,
        badge: ListBadge(art: .coinPrincipe, face: Color(red: 1, green: 0.784, blue: 0), lip: Color(red: 0.878, green: 0.659, blue: 0)),
        endsAt: nil,
        places: [
            ListPlace(
                restaurantID: "izakaya",
                name: "Izakaya",
                cuisine: "Izakaya · Japanese",
                priceLevel: nil,
                latitude: 38.7156413,
                longitude: -9.1469674,
                tag: "Japanese tavern",
                layout: .lead,
                blurb: "Tiago Penão's Japanese tavern, first in Cascais and since late 2025 in an old ceramics factory in Príncipe Real. A long counter facing the open kitchen, neon and hip-hop. Grilled skewers, sandos and rice bowls with sake cocktails, not sushi. Loud by design.",
                order: nil,
                photos: [.photoRamen]
            ),
            ListPlace(
                restaurantID: "coyo-taco-principe-real",
                name: "Coyo Taco",
                cuisine: "Tacos · Mexican",
                priceLevel: nil,
                latitude: 38.7156866,
                longitude: -9.1463754,
                tag: "Tacos",
                layout: .inset,
                blurb: "A taqueria that started in Miami. The corn tortillas are pressed by hand in house, and a window on the street serves drinks to the people waiting. About twenty seats and no reservations, so expect a wait at dinner.",
                order: nil,
                photos: [.photoSardines]
            ),
            ListPlace(
                restaurantID: "mercearia-do-seculo",
                name: "Mercearia do Século",
                cuisine: "Portuguese",
                priceLevel: 2,
                latitude: 38.7154315,
                longitude: -9.147861,
                tag: "Home cooking",
                layout: .pair,
                blurb: "A tiny restaurant run by a couple: Fernanda cooks Portuguese home food and her husband looks after the room and the wine. It began as a grocery. Dinner only, Tuesday to Saturday, and you should book because walk-ins are often turned away.",
                order: nil,
                photos: [.photoSardines, .photoRamen]
            ),
            ListPlace(
                restaurantID: "snob",
                name: "Snob",
                cuisine: "Bar · Portuguese",
                priceLevel: 2,
                latitude: 38.7152174,
                longitude: -9.1476157,
                tag: "Late",
                layout: .lead,
                blurb: "A bar that serves dinner, open since 1964 and for decades the late-night haunt of Lisbon's journalists. You ring the bell to get in. New owners took over in 2024 and kept the wood panelling, the green leather and the menu. Open until two.",
                order: "Order the bife à Snob, the croquettes and the mango mousse.",
                photos: [.photoSardines]
            ),
            ListPlace(
                restaurantID: "entropia",
                name: "Entropia",
                cuisine: "Small plates",
                priceLevel: 2,
                latitude: 38.7107078,
                longitude: -9.1457667,
                tag: "No concept",
                layout: .inset,
                blurb: "Opened in 2025 in Bica. Thirty seats at most, dim, loud and full, with a short menu that chef José Bonneville refuses to pin to one cuisine. Dinner only, and it fills fast.",
                order: nil,
                photos: [.photoSardines]
            ),
            ListPlace(
                restaurantID: "karater-georgian-bistro",
                name: "Karater Georgian Bistro",
                cuisine: "Georgian",
                priceLevel: 2,
                latitude: 38.7121876,
                longitude: -9.1441946,
                tag: "Georgian",
                layout: .pair,
                blurb: "Georgian cooking in Bairro Alto from chef Guram Baghdoshvili, in a restored old dairy with thirty seats. Plates to share, with Georgian amber wines to match.",
                order: nil,
                photos: [.photoSardines, .photoRamen]
            )
        ]
    )
}
// swiftlint:enable line_length file_length type_body_length
