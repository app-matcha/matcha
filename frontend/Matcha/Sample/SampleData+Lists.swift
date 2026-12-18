//
//  SampleData+Lists.swift
//  Matcha
//

#if DEBUG
    import Foundation

    extension SampleData {
        /// SampleLists.json holds the lists in the backend's list detail shape, generated from the dataset repo's
        /// lists/*.yaml and maps.csv. The featured list runs to the end of this month, so its badge is always live.
        static let lists: [PlaceList] = decode([ListDetailResponse].self, from: "SampleLists").enumerated()
            .map { index, detail in
                let list = detail.list
                guard index == 0 else { return list }
                return PlaceList(
                    id: list.id,
                    title: list.title,
                    kind: list.kind,
                    lede: list.lede,
                    closing: list.closing,
                    cover: list.cover,
                    badge: list.badge,
                    endsAt: Calendar.current.dateInterval(of: .month, for: .now)?.end,
                    places: list.places
                )
            }

        /// Stand-ins for Explore's shelves until the sample data has its own.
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
    }
#endif
