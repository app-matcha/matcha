//
//  View+SampleEnvironment.swift
//  Matcha
//

#if DEBUG
    import SwiftUI

    extension View {
        /// What `MatchaApp` puts in the environment, on sample data, for previews.
        func sampleEnvironment(_ services: AppServices = .sample()) -> some View {
            environment(services)
                .environment(\.photoLoader, services.photos)
                .environment(
                    SavedStore(
                        restaurants: services.restaurants,
                        interactions: services.interactions,
                        savedIDs: SampleData.savedRestaurantIDs
                    )
                )
                .environment(AccountStore(auth: services.auth))
        }
    }
#endif
