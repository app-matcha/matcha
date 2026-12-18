//
//  DiscoverViewModel+Sample.swift
//  Matcha
//

#if DEBUG
    extension DiscoverViewModel {
        /// A deck on sample data, for previews.
        static func sample(_ services: AppServices = .sample()) -> DiscoverViewModel {
            DiscoverViewModel(
                restaurants: services.restaurants,
                interactions: services.interactions,
                location: services.location
            )
        }
    }
#endif
