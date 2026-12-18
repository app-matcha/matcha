//
//  SampleData+Lists.swift
//  Matcha
//

import SwiftUI

// NOTE: generated from the dataset repo's lists/*.yaml and maps.csv. Cuisine lines, hot and new picks,
// and visits are stand-ins until the lists endpoints and visit confirmation exist.
// swiftlint:disable line_length file_length
extension SampleData {
    static let lists: [PlaceList] = [
        top5AsianInLisbon,
        sushiWorthBooking,
        italianDoneRight,
        oldSchoolLisbon,
        petiscosToShare,
        tastingMenusForABigNight,
        caisDoSodre,
        principeRealTableByTable,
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
        "galeto": 2,
    ]

    private static let top5AsianInLisbon = PlaceList(
        id: "top-5-asian-in-lisbon",
        title: "Top 5 Asian in Lisbon",
        kind: .ranked,
        lede: "Five Asian stops, from a bowl of Lanzhou noodles to a whole market.",
        closing: "Visit all five to earn the badge.",
        cover: urls(
            "https://lh3.googleusercontent.com/gps-cs-s/ALf8eb7YAGQHZ_1k68ixJeDfofcjcWmgCYWSkk8YTkFE8jTfhpYZAyak8UHqiB_F1vB77IMNPnYY2SFpneoBcbA_HsszNeNtlzlmj3TPCxxv6LnQNz6RSDw2q-OZyWd1G6OF5kG2zwHp=w1200-h1200-k-no-rj-l85"
        )
        .first,
        badge: .asian,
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
                blurb:
                    "A plain, no-frills Chinese noodle house in Parque das Nações, known for its Lanzhou beef noodle soup with noodles made in house.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ALf8eb7YAGQHZ_1k68ixJeDfofcjcWmgCYWSkk8YTkFE8jTfhpYZAyak8UHqiB_F1vB77IMNPnYY2SFpneoBcbA_HsszNeNtlzlmj3TPCxxv6LnQNz6RSDw2q-OZyWd1G6OF5kG2zwHp=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "Go for the whole thing. An Asian supermarket downstairs, and above it a self-service food court where a handful of stalls, from Thai to Korean, share the same tables.",
                order: "Order the pad thai at Asian Kitchen, then shop downstairs.",
                photos: urls(
                    "https://vqyzwmojbtjvxuypengi.supabase.co/storage/v1/object/public/restaurant-photos/google/ChIJAYrxkPozGQ0R7AhzParkqQc.jpeg"
                )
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
                blurb:
                    "A tiny noodle and wonton shop off Avenida de Roma, with a few stools inside and tables on the pavement. Handmade noodles, numbing Sichuan pepper and low prices. No reservations and cash only, so expect a queue.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9TQXj_rqskBX6pAWBuq6g1A0V3uhGkOc3gzHhcHua7tgbLd0qq1aUOG9rnWRIdiwyeMHuOJ8Eb2uLL2o3QBCB-ZiOV3y39m4ZflkbwbIocmeFGcAeONqb7SDqdd-mUhqp0_X5K6dQ=w1200-h1200-k-no-rj-l85",
                    "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9TPRnuYytZt_L0m3eqAWqt5bDWAjPTBy5e4zYTIM66Lj6_uDPmVUZvcynTjhjhdpxtjl-L7x9N1ytR-Y_AAYm4z_JPoXwgzNB-nLFZyxX0i6SRJYecxRR86Twk0T1bU4u_FN1bLvjIEpGGL=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "A tiny, plain Chinese street-food kitchen by Campo Pequeno, with chef Benja at the wok in an open kitchen. Very few seats and it fills fast, so go early.",
                order: "Order the biang biang noodles.",
                photos: urls(
                    "https://vqyzwmojbtjvxuypengi.supabase.co/storage/v1/object/public/restaurant-photos/google/ChIJa8dojaczGQ0RdwpD10s8csU.jpeg",
                    "https://vqyzwmojbtjvxuypengi.supabase.co/storage/v1/object/public/restaurant-photos/google/ChIJa8dojaczGQ0RdwpD10s8csU-1.jpeg"
                )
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
                blurb:
                    "Japanese small plates made for sharing, in a dark room with a long counter and loud music. A neon on the wall reads \"Omakase is Dead\". Sushi is a small part of the menu. Dinner only.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ALf8eb5em85UAO7ACeITVClxc2-bU6zvgftT8Nqa4obG98_UuPjil_IzGQA5YID0tVZFcftSglxV2cEXkK5WkGct56oV_0hxQTTRVKj1PpzfBmJqUwFaxKOpzYvx61FNsh5mPvGQeNiE5KJIaoiX=w1200-h1200-k-no-rj-l85"
                )
            ),
        ]
    )

    private static let sushiWorthBooking = PlaceList(
        id: "sushi-worth-booking",
        title: "Sushi worth booking",
        kind: .tagged,
        lede: "Seven Japanese tables in Lisbon, from fourteen seats in Picoas to a twelfth floor with a view.",
        closing: "Booked yet?",
        cover: urls(
            "https://lh3.googleusercontent.com/gps-cs-s/ALf8eb5em85UAO7ACeITVClxc2-bU6zvgftT8Nqa4obG98_UuPjil_IzGQA5YID0tVZFcftSglxV2cEXkK5WkGct56oV_0hxQTTRVKj1PpzfBmJqUwFaxKOpzYvx61FNsh5mPvGQeNiE5KJIaoiX=w1200-h1200-k-no-rj-l85"
        )
        .first,
        badge: .sushi,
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
                blurb:
                    "Japanese small plates made for sharing, in a dark room with a long counter and loud music. A neon on the wall reads \"Omakase is Dead\". Sushi is a small part of the menu. Dinner only.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ALf8eb5em85UAO7ACeITVClxc2-bU6zvgftT8Nqa4obG98_UuPjil_IzGQA5YID0tVZFcftSglxV2cEXkK5WkGct56oV_0hxQTTRVKj1PpzfBmJqUwFaxKOpzYvx61FNsh5mPvGQeNiE5KJIaoiX=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "Fourteen seats in Picoas, ten of them at the counter, and one omakase menu a night from Tokyo-born chef Shinya Koike. It follows the fish of the day and is not only sushi. Dinner only, in two seatings, and booking is required.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9Qa-IgVtD_bkIrwanz-FPKmrZljOScTvPXa1-rd336OAi6qjRy6Inno9qCjdXN-1gGH-EI0JBslvAon4hikIbaFJEsJ0HWeUT54uXp29opZuye4rAFXwPMoQHNxlintKor3zoN29HsnG2V6=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "A Dubai import on the twelfth floor of the ME Lisbon hotel. Japanese sharing plates, a robata grill and a sushi bar, with a view over the city. Late in the evening it turns into a lounge, with DJs on weekend nights.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ALf8eb7N_sDbLlnCjF7GrdW3s8DpSXH0CWO3VF9GA6UTGRTTiTXPnkxAHKpMKdCMaL6_6P7cik8Gxicm75cpQJ4TiUkKdMqpjKA40ahUv3SEHW558SMxNLexM0DGVKRWV-Uu6u89H0N-DfY7vCPd=w1200-h1200-k-no-rj-l85",
                    "https://lh3.googleusercontent.com/gps-cs-s/ALf8eb6rL7uswqho08NGH1AFgSaXfusV_8cei3ez_nm_lMKFOFhdWu8Zm2bTZPe75rE-N0qqiqDcvezLOqpDZzBdO4GB_5ZEYzUOzsLZUkuYKIJ0HuKO9uBGW8B4WB2RqfojuQvIWczJtz7U3cM=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "A sushi house on Avenida de Roma from chef Flávio Fukumura, with a few hot dishes. You can order à la carte, take a chef's-choice combination for two or a tasting menu, and there is a set lunch.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ALf8eb53Yx5HTCfNgNLqdspFC2mkLejDelwG4ikCafkNcO-AIboXDC0d6aDuUxqdiSUGvi9V9-OiR4SjF__7qxAbeUVqP_GnYhgkG6VmYR2PFvBkD468xl2wZeXlqL23lFVJ3Ndc6qcSukF-OdLS=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "Tiago Penão's Japanese tavern, first in Cascais and since late 2025 in an old ceramics factory in Príncipe Real. A long counter facing the open kitchen, neon and hip-hop. Grilled skewers, sandos and rice bowls with sake cocktails, not sushi. Loud by design.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ALf8eb7Lw8mDqxm-o4RvgtnkGOAZsXV8qFG3IX_5fcZHaJMrJ9HBAdHO4iplm6Y6tvOGJrxbS9e0_U_aiB8RDzAxFNjNZdE9qTeNOADWDk27J4HVP4U0tGsPSrHxlYm9Llfur5HijqulktR8Arf-=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "A vast room on Avenida da Liberdade under a golden dragon skeleton. The menu runs from India and Thailand to China and Japan, with a dedicated sushi counter. Expensive.",
                order: nil,
                photos: urls(
                    "https://vqyzwmojbtjvxuypengi.supabase.co/storage/v1/object/public/restaurant-photos/google/ChIJNcFDccMzGQ0RF7shtMnI4-Y.jpeg",
                    "https://vqyzwmojbtjvxuypengi.supabase.co/storage/v1/object/public/restaurant-photos/google/ChIJNcFDccMzGQ0RF7shtMnI4-Y-1.jpeg"
                )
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
                blurb:
                    "A traditional Japanese restaurant and members' club, opened in 2015 as a tribute to sushi master Takashi Yoshitake. Calm and quiet, with a sushi counter. Lunches and Tuesday and Wednesday dinners are open to everyone. Thursday to Saturday dinners go to members first.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9SZz8ZHnW0kvpIVixUwm6mU2Q0IkL8dCqeCyLwyvrQKAZ3xLBRQTurJQuNi-86r8Kg8YLhkonPasNVM3gTCzVkfn77VCI6A7j0jPtsva13_efLbnMKF7Cy6vBJ1uhYqjSIR5o5pcw=w1200-h1200-k-no-rj-l85"
                )
            ),
        ]
    )

    private static let italianDoneRight = PlaceList(
        id: "italian-done-right",
        title: "Italian done right",
        kind: .tagged,
        lede: "Five Italian tables in Lisbon, each one good at a different thing.",
        closing: "Hungry yet?",
        cover: urls(
            "https://lh3.googleusercontent.com/gps-cs-s/ALf8eb7kSPybmKqBrIjAdoEEMl859NF8Gl3WofXlVD3FAdzXB6NPee-fQo7ceK_H5-yhovsIM_3npoHclmiLX50GnfMyBUpfmv8A_aK4aoCrzGfw2mYQL56d5o1o_t7gTBgrNDXUeg=w1200-h1200-k-no-rj-l85"
        )
        .first,
        badge: .italian,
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
                blurb:
                    "The Italian restaurant of the Sublime Lisboa hotel, with its own door on the street. White tablecloths, low light and formal service, and classic Italian cooking from chef Isaac Kumi with pasta made in house. No pizza. It is not cheap.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ALf8eb7kSPybmKqBrIjAdoEEMl859NF8Gl3WofXlVD3FAdzXB6NPee-fQo7ceK_H5-yhovsIM_3npoHclmiLX50GnfMyBUpfmv8A_aK4aoCrzGfw2mYQL56d5o1o_t7gTBgrNDXUeg=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "Fewer than twenty seats in Alfama, by candlelight. A short menu: a few plates to share and four or five handmade pastas. Open Wednesday to Sunday, and you should book.",
                order: "Order the carbonara.",
                photos: urls(
                    "https://vqyzwmojbtjvxuypengi.supabase.co/storage/v1/object/public/restaurant-photos/google/ChIJ34cYANQ1GQ0RMuwV4enxrfc.jpeg",
                    "https://vqyzwmojbtjvxuypengi.supabase.co/storage/v1/object/public/restaurant-photos/google/ChIJ34cYANQ1GQ0RMuwV4enxrfc-1.jpeg"
                )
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
                blurb:
                    "Sourdough pizza with toppings you would not expect, eaten by hand in a tiny, packed room with natural wine. Part of the menu is always changing. No reservations: you put your name down at the door and wait, or take it away.",
                order: nil,
                photos: urls(
                    "https://vqyzwmojbtjvxuypengi.supabase.co/storage/v1/object/public/restaurant-photos/google/ChIJkzqtM9k1GQ0R71UtnA3QIEs.jpeg",
                    "https://vqyzwmojbtjvxuypengi.supabase.co/storage/v1/object/public/restaurant-photos/google/ChIJkzqtM9k1GQ0R71UtnA3QIEs-1.jpeg"
                )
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
                blurb:
                    "Italian and Greek on one menu, side by side: pizzette, fresh pasta, grilled skewers and pita with tzatziki. Dinner only, every day.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ALf8eb5AD26ITHYoo5J8Rac-JpkzbctZzKgp6UtKDnAaMzYyF6tShLfNdERpttqLpVLvdszqOEJjgwoqBxtXyyTTkMWQaks9bGchBB75xLEwj-yAPjNep-55UWnXqgVIGProYjgITK4ud1kYX7w=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "A pizzeria and Italian kitchen in Areeiro. Round pizzas, Roman-style pizza in pala and a stuffed version of it, plus pasta made in house.",
                order: "Order the carbonara and the tiramisù.",
                photos: urls(
                    "https://vqyzwmojbtjvxuypengi.supabase.co/storage/v1/object/public/restaurant-photos/google/ChIJecr9x3ozGQ0RbAFQsad33b8.jpeg",
                    "https://vqyzwmojbtjvxuypengi.supabase.co/storage/v1/object/public/restaurant-photos/google/ChIJecr9x3ozGQ0RbAFQsad33b8-1.jpeg"
                )
            ),
        ]
    )

    private static let oldSchoolLisbon = PlaceList(
        id: "old-school-lisbon",
        title: "Old-school Lisbon",
        kind: .tagged,
        lede: "Seven places that have been open forever. Everyone from Lisbon knows them, or should.",
        closing: "How many have you been to?",
        cover: urls(
            "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9TdhoKOtwEIMRw87hn2jFtGUipeqNqk2boJGO5NTvwShdH9UEUVROvWRtKK_Lh3Q1T9yRIoXj4KNMdcooiVnVNyYna_G7XLI1XFlHs8OLC3SAtqfuQXZ4oAFy3RAlWF53kVlbKkvjMzv8P0=w1200-h1200-k-no-rj-l85"
        )
        .first,
        badge: .oldSchool,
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
                blurb:
                    "A snack bar from 1966 where you eat at long zigzag counters on swivel chairs. Open every day from 7:30 in the morning until 3:30 at night, closed only on 1 May, with the whole menu served until closing. Prices go up after ten at night.",
                order: "Order the bife à Galeto, and a croquette while you wait.",
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9TdhoKOtwEIMRw87hn2jFtGUipeqNqk2boJGO5NTvwShdH9UEUVROvWRtKK_Lh3Q1T9yRIoXj4KNMdcooiVnVNyYna_G7XLI1XFlHs8OLC3SAtqfuQXZ4oAFy3RAlWF53kVlbKkvjMzv8P0=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "Opened in 1974 by a family from Monção and still run by them. Several floors, a long menu of traditional Portuguese cooking with a lot of shellfish, and walls covered in photos of its guests. Loud and always full, so book.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9Q4QpJ7iBOnLunXd5kIn6mY8rBq-zOgg_v3A81p1wzPDPWi-rRpjlvCtDZ4TKlr3mvtVDZAj2yN4qnwIHgsoDKDftUrTV4QLoYUwCOFjyG4U2342Hx-_veka6GsaV9OhX0WuILwnrR7rwr2=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "Open since 1936, in the shape it took in the 1960s: dark wood panelling, white tablecloths and waiters who finish dishes beside your table. Two dining rooms, and a counter with a dozen stools where you can eat something lighter.",
                order: "Order the croquettes at the counter, and the crêpes Suzette, flamed beside the table.",
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9S3J3T6Vb732D1NG23oFcCzRs1QMVvdJF5dH8SOey4036RvbWG67Iad4zbyJ-uGwsuL-HsuoLL0jgzeOOJP0Ga0STEbC-Sgavgdp4IZcQjZ4vIBfLY-5RFm0wqLNwCWel9IUW-d=w1200-h1200-k-no-rj-l85",
                    "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9Q1SEs-5AOgi4bZCxo8KnTIqoQtlzgNCho3lvsXraOART-7wiwZdQC9sz6MbG8ezYt9iSH6WHylAoT7k5qBeQGyd0t3cFBy3SuG2cQjxubgYEZPsfcB0QOTntkJuVdcvRNPvHFaDA=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "A family house that turned one hundred in 2026, now in its third generation. Traditional Portuguese cooking on white tablecloths, under walls of football photos: the late Emílio Andrade, who ran it for decades, was Benfica member number one.",
                order: "Order the cabidela rice or the pataniscas.",
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ALf8eb4rNYA5jLLuHFSCPW2sMQYJSaya6-fel84FliRLQQXhWdnpSJuaWKexcDKFJcl0KjRXjfStHO3w-9WQFdgM5FO3pKNwvkhx8DeQ742HwYv9nKO_9rSWzUattQWQ10u13Egoc4CWag=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "A beer hall since 1836, the oldest in Lisbon, inside a former convent with tiled walls, vaulted ceilings and a cloister courtyard. Huge and loud. You go for the room first, and for steak and seafood second.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9Q6nGaT6SioGvJVM8leeUHgZ35NU98iw73hQdG9tqHqYlrzCrKRn4uEZulNfKywWfmOPLiyq-STsPmcvX7YXAgRempkwld7l2TIu7oE-YjWkWsdyYtO-PcO-W2jGwEO_V-A5uEc=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "A bar that serves dinner, open since 1964 and for decades the late-night haunt of Lisbon's journalists. You ring the bell to get in. New owners took over in 2024 and kept the wood panelling, the green leather and the menu. Open until two.",
                order: "Order the bife à Snob, the croquettes and the mango mousse.",
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9TpFSSjHqEcn3QUlwEKFqxlzHfiMjSHXuM9rpOPCfULP7w8wmEGtd7mcF1JCKASZZCIGcCEmbytCHaO8eQkjtiU8S8Iii22RpZnjdm8w9Q52_Roc87ivv2kqbwGKyFQ5FWTq9C5=w1200-h1200-k-no-rj-l85",
                    "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9SASc3y3q9jVh1wWjWPRD7Glb9PtLAuQnsHSfc5wo2qdWi557UqQxi91hL1YZdR1_hJO7hKiWm-5uxPqcXVd1tcsS-1FfxZollpUWTgyM_t0NLFsoT2NOe91Uf63iwe-NOR_qAMMcTRmc1y=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "Ring the bell at the closed door by parliament. Inside is a small, dark house in mahogany and red velvet that has served the same steak since 1982.",
                order: "Order the bife à Café de São Bento, in its cream sauce.",
                photos: urls(
                    "https://vqyzwmojbtjvxuypengi.supabase.co/storage/v1/object/public/restaurant-photos/google/ChIJZ17dkH0zGQ0Rk21Hmay_wD8.jpeg",
                    "https://vqyzwmojbtjvxuypengi.supabase.co/storage/v1/object/public/restaurant-photos/google/ChIJZ17dkH0zGQ0Rk21Hmay_wD8-1.jpeg"
                )
            ),
        ]
    )

    private static let petiscosToShare = PlaceList(
        id: "petiscos-to-share",
        title: "Petiscos to share",
        kind: .tagged,
        lede: "Three places where the right order is a bit of everything for the table.",
        closing: "Who are you bringing?",
        cover: urls(
            "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9QuUXjk_Vvp7Guf6y2m9HP1-OlIoNHVDDFosSh_T3RQXoXxEG3QKa4wNerLsA7sCHP338DIoVj4rf82IOBzUtEdDQGQutonBBac3Ri7ptIcrvT4GV8mnFuXesyDtdV05tI-aqZY6EecPacj=w1200-h1200-k-no-rj-l85"
        )
        .first,
        badge: .petiscos,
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
                blurb:
                    "An old Mouraria tavern reopened by a young team in 2019. Traditional Portuguese plates to share, from a blackboard that keeps changing, in a small and loud room. Tables book out weeks or months ahead, and there is a waiting list at the door every day. The wait can be very long, and it is worth it.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9QuUXjk_Vvp7Guf6y2m9HP1-OlIoNHVDDFosSh_T3RQXoXxEG3QKa4wNerLsA7sCHP338DIoVj4rf82IOBzUtEdDQGQutonBBac3Ri7ptIcrvT4GV8mnFuXesyDtdV05tI-aqZY6EecPacj=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "Portuguese cooking brought up to date, eaten mostly at a tiled counter around the kitchen. The menu changes often.",
                order: "Order the oysters.",
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9S10LXzIghBzQFmt8AB9u8t7iDmlFVkP3B53eyg1lUTwyD8698HJAG4qktrgntPFT6mV3p4rA1YI_fOTF5tQQJ8Qs9aXlReedUfZhefjSGgvDCC9bj7GUu4Fg9FEgyJc-pwYCXB=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "One of the oldest houses in Príncipe Real, reopened in 2018 with its tiles and its green wooden booths. Portuguese cooking, with petiscos to share as well as full dishes. Lively, and it keeps tables for walk-ins.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ALf8eb6NHOzZQUTYNmc2j_Qft6uNpGiDSxr50qNUOGIs8jpQf9LxB0DcveOSTf4A9hav1LQ4d8NpeXqAzcOZVG5f_CIMLUVqakm1hFg0n-YgFowxYWQD0QleEhzwL_4xmcYt7I1__Pm2=w1200-h1200-k-no-rj-l85",
                    "https://lh3.googleusercontent.com/gps-cs-s/ALf8eb5BuTyU884kPH-cEeXkCWMOkutyyxfI2JfA775BA0ezOrh_xPECM4g278Tfuaotdws78aeT-ybjpldM6c-RoiH69e0qYSkxdPsvBUiEmuYmk_buCVcCr06sNPjBACTPR6GCYqk=w1200-h1200-k-no-rj-l85"
                )
            ),
        ]
    )

    private static let tastingMenusForABigNight = PlaceList(
        id: "tasting-menus-for-a-big-night",
        title: "Tasting menus for a big night",
        kind: .tagged,
        lede: "Four dining rooms for the dinners you plan ahead.",
        closing: "What are you celebrating?",
        cover: urls(
            "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9T-p9k5NSPddW_698accL_Qjy9-xd32wBfDZpZM0tvMZiiqxhXeZremGwh_uO_x2FnEjBsl0aj2m-rwIxGjOSzXSgFJuP7_IlZjBvPYbSgA-0RzP-XwIoVIuzJYoV6yBXlA9IZ7pj5P5uLp=w1200-h1200-k-no-rj-l85"
        )
        .first,
        badge: .tasting,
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
                blurb:
                    "One Michelin star at the Altis Belém Hotel, by the river. Chef André Cruz builds his Semente menus on Portuguese produce, in six, seven or eight courses, each with a vegetarian version. Dinner only.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9T-p9k5NSPddW_698accL_Qjy9-xd32wBfDZpZM0tvMZiiqxhXeZremGwh_uO_x2FnEjBsl0aj2m-rwIxGjOSzXSgFJuP7_IlZjBvPYbSgA-0RzP-XwIoVIuzJYoV6yBXlA9IZ7pj5P5uLp=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "One Michelin star inside the Four Seasons Hotel Ritz, with its own door on the street. Just 28 seats and an open kitchen, where chef Rodolfo Lavrador reworks Portuguese recipes in two tasting menus. Dinner only.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9RWHipOp8pPZO-RlXXMg6CmEP2OYm6n0BF1XYytahLH41sIbxh_I81dxENHMDFd2Da82eHTGT__tho0P9vlRaXJCI4ukYIoYDAU1ujR6GTT8utVjQVeSNo3xXvfFqlMsRLQpkgKPzlP8rP8=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "Fourteen seats in Picoas, ten of them at the counter, and one omakase menu a night from Tokyo-born chef Shinya Koike. It follows the fish of the day and is not only sushi. Dinner only, in two seatings, and booking is required.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9Qa-IgVtD_bkIrwanz-FPKmrZljOScTvPXa1-rd336OAi6qjRy6Inno9qCjdXN-1gGH-EI0JBslvAon4hikIbaFJEsJ0HWeUT54uXp29opZuye4rAFXwPMoQHNxlintKor3zoN29HsnG2V6=w1200-h1200-k-no-rj-l85",
                    "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9Tz5v2s9BB9VormKqn0rp-ZFrV7cs3dVTzbEoCJAt3lhO2ePuP8dvANTir1-aXQxz-RX9GNPN8aKKqxte1C2sjhjZjamlks4X0YE0IvEp5wYUUgvCc0t5KPSZGfy-wRKiRnF8VdjAbZvF7j=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "Chef Marlene Vieira won her Michelin star in 2025. She cooks in an open kitchen ringed by a counter, at the cruise terminal next to Alfama. Two surprise tasting menus, in nine or twelve moments, mostly fish and seafood. Dinner only.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ALf8eb6rdHLcnF6qiLomhk4aELmjNq8_aC0x3puonYq2opbq5KvwuyB0zMF0ZXDOlrse2KlGp0Ah8SOHcgOVtVBRa2r4MzDI9ZtqX0ja3av0_poKA7PSBL-tKFn5qG_zvxsxtGbnwi92wmJBrio3=w1200-h1200-k-no-rj-l85"
                )
            ),
        ]
    )

    private static let caisDoSodre = PlaceList(
        id: "cais-do-sodre",
        title: "Cais do Sodré",
        kind: .tagged,
        lede: "Five tables a few minutes from the market.",
        closing: "Which one first?",
        cover: urls(
            "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9S10LXzIghBzQFmt8AB9u8t7iDmlFVkP3B53eyg1lUTwyD8698HJAG4qktrgntPFT6mV3p4rA1YI_fOTF5tQQJ8Qs9aXlReedUfZhefjSGgvDCC9bj7GUu4Fg9FEgyJc-pwYCXB=w1200-h1200-k-no-rj-l85"
        )
        .first,
        badge: .cais,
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
                blurb:
                    "Portuguese cooking brought up to date, eaten mostly at a tiled counter around the kitchen. The menu changes often.",
                order: "Order the oysters.",
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9S10LXzIghBzQFmt8AB9u8t7iDmlFVkP3B53eyg1lUTwyD8698HJAG4qktrgntPFT6mV3p4rA1YI_fOTF5tQQJ8Qs9aXlReedUfZhefjSGgvDCC9bj7GUu4Fg9FEgyJc-pwYCXB=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "A brasserie opened in 2022 and styled after the old Lisbon cafés, in red velvet, dark wood and brass. The open kitchen sits in the middle with a counter around it. The cooking leans French but is not only French.",
                order: nil,
                photos: urls(
                    "https://vqyzwmojbtjvxuypengi.supabase.co/storage/v1/object/public/restaurant-photos/google/ChIJk6L3mZg1GQ0Rx4EILWXw1Vc.jpeg",
                    "https://vqyzwmojbtjvxuypengi.supabase.co/storage/v1/object/public/restaurant-photos/google/ChIJk6L3mZg1GQ0Rx4EILWXw1Vc-1.jpeg"
                )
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
                blurb:
                    "Sourdough pizza with toppings you would not expect, eaten by hand in a tiny, packed room with natural wine. Part of the menu is always changing. No reservations: you put your name down at the door and wait, or take it away.",
                order: nil,
                photos: urls(
                    "https://vqyzwmojbtjvxuypengi.supabase.co/storage/v1/object/public/restaurant-photos/google/ChIJkzqtM9k1GQ0R71UtnA3QIEs.jpeg",
                    "https://vqyzwmojbtjvxuypengi.supabase.co/storage/v1/object/public/restaurant-photos/google/ChIJkzqtM9k1GQ0R71UtnA3QIEs-1.jpeg"
                )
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
                blurb:
                    "A steakhouse that dry-ages its beef on site, with the ageing chamber by the door and a counter facing the open kitchen. The big cuts are sold by weight and made for sharing.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ALf8eb7lB49vjZzeRnFPlws_XxN_O49t8I4zT9UmupaV2mG320sR3sPyUE65Q2POo59hFxzAHTJ2ocePaCWa1MlVT31MWHQSNoYkm6f6rzOPlWdmyfw7-XS5G5U5MgVt3MaRamXSxLvoEHura_-7=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "Japanese small plates made for sharing, in a dark room with a long counter and loud music. A neon on the wall reads \"Omakase is Dead\". Sushi is a small part of the menu. Dinner only.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ALf8eb5em85UAO7ACeITVClxc2-bU6zvgftT8Nqa4obG98_UuPjil_IzGQA5YID0tVZFcftSglxV2cEXkK5WkGct56oV_0hxQTTRVKj1PpzfBmJqUwFaxKOpzYvx61FNsh5mPvGQeNiE5KJIaoiX=w1200-h1200-k-no-rj-l85"
                )
            ),
        ]
    )

    private static let principeRealTableByTable = PlaceList(
        id: "principe-real-table-by-table",
        title: "Príncipe Real, table by table",
        kind: .tagged,
        lede: "Six places in and around Príncipe Real, one for each kind of night.",
        closing: "Picked one?",
        cover: urls(
            "https://lh3.googleusercontent.com/gps-cs-s/ALf8eb7Lw8mDqxm-o4RvgtnkGOAZsXV8qFG3IX_5fcZHaJMrJ9HBAdHO4iplm6Y6tvOGJrxbS9e0_U_aiB8RDzAxFNjNZdE9qTeNOADWDk27J4HVP4U0tGsPSrHxlYm9Llfur5HijqulktR8Arf-=w1200-h1200-k-no-rj-l85"
        )
        .first,
        badge: .principe,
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
                blurb:
                    "Tiago Penão's Japanese tavern, first in Cascais and since late 2025 in an old ceramics factory in Príncipe Real. A long counter facing the open kitchen, neon and hip-hop. Grilled skewers, sandos and rice bowls with sake cocktails, not sushi. Loud by design.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ALf8eb7Lw8mDqxm-o4RvgtnkGOAZsXV8qFG3IX_5fcZHaJMrJ9HBAdHO4iplm6Y6tvOGJrxbS9e0_U_aiB8RDzAxFNjNZdE9qTeNOADWDk27J4HVP4U0tGsPSrHxlYm9Llfur5HijqulktR8Arf-=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "A taqueria that started in Miami. The corn tortillas are pressed by hand in house, and a window on the street serves drinks to the people waiting. About twenty seats and no reservations, so expect a wait at dinner.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9Te-ZlfuWbL44MEamqvV_n_mEkHIo9oWz2FIj_wq63dRyrAPdlJJyBSVFZcmPz0fWMI09jsSJz3j93W0_23e7Hv5qPrJAV00tRx17qhlcUs7FHuJ7V57iKC-YkNYXhvUMtkRxo3=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "A tiny restaurant run by a couple: Fernanda cooks Portuguese home food and her husband looks after the room and the wine. It began as a grocery. Dinner only, Tuesday to Saturday, and you should book because walk-ins are often turned away.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9TUkJDCFqUHwrAOmRYAhN-FpClWbgjH0ZWah8IBxgZu42YtryLBcZyYQTskmcBs-grKws_Jz1SaydhvphhXy-DZlBUgWHRJKH_TQg0oS1pUjOXDIQBGReCBEYMW3hplgU1e7p-8OCmNAcKU=w1200-h1200-k-no-rj-l85",
                    "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9SFV7-_Dy77Pk6a-HYwP1ZehYgHn2lmx4XyOCP8tG1eLKypgRSmS_DKKyyLvRvCHtbZFPEkX3uy14Gy2bRCrsnmXpyi9xiBbZZ8QNP1syESHasqACOx-RyXvU3bBLBwgR3f2EN1=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "A bar that serves dinner, open since 1964 and for decades the late-night haunt of Lisbon's journalists. You ring the bell to get in. New owners took over in 2024 and kept the wood panelling, the green leather and the menu. Open until two.",
                order: "Order the bife à Snob, the croquettes and the mango mousse.",
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9TpFSSjHqEcn3QUlwEKFqxlzHfiMjSHXuM9rpOPCfULP7w8wmEGtd7mcF1JCKASZZCIGcCEmbytCHaO8eQkjtiU8S8Iii22RpZnjdm8w9Q52_Roc87ivv2kqbwGKyFQ5FWTq9C5=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "Opened in 2025 in Bica. Thirty seats at most, dim, loud and full, with a short menu that chef José Bonneville refuses to pin to one cuisine. Dinner only, and it fills fast.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ANWiy9QM64UhQLbrNff9ulHyLjnz50uWBneSWDk3Z4helz2hjInTJVvk-ItY08htdy9vWekrpNN63R8q_5ygj7Pco8FFVsTgkxdDbD_vImryjd2xIHevjytmY4sqNhVaqHhu8LEEaiL5LIqE-Zc=w1200-h1200-k-no-rj-l85"
                )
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
                blurb:
                    "Georgian cooking in Bairro Alto from chef Guram Baghdoshvili, in a restored old dairy with thirty seats. Plates to share, with Georgian amber wines to match.",
                order: nil,
                photos: urls(
                    "https://lh3.googleusercontent.com/gps-cs-s/ALf8eb4ffs1rTJyTtMISLHC14MQIGuNWr8M-frvotBzQ1zA9w1Q7pKSUx4QJR1aKj7y6lRsorlLL294C1-2EFoJn1T1EqZSjVn_la_rVJmcfLcqnpPpM4bZQdUaa60patK5ZlnjQyR8-f4JDlgI=w1200-h1200-k-no-rj-l85",
                    "https://lh3.googleusercontent.com/gps-cs-s/ALf8eb7l8VbYFntxhQsfHZNQ-8EScF514_QBv5GphL8uJPNj9ZbQnlrE2kjLi170CmILjAenC4bvDMnUsnT1Otv92Cp_9GoeBPeN9Jgx-PXVompMQrUtG9RmyQd0MKTFXwy7y6sk1onRaVTjpl2D=w1200-h1200-k-no-rj-l85"
                )
            ),
        ]
    )

    nonisolated private static func urls(_ strings: String...) -> [URL] {
        strings.compactMap(URL.init(string:))
    }
}
// swiftlint:enable line_length file_length
