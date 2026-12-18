//
//  AppServices+Sample.swift
//  Matcha
//

#if DEBUG
    import Foundation

    extension AppServices {
        /// Services that serve `SampleData` in the state `scenario` asks for, after `delay`, and never reach the
        /// network for content.
        static func sample(_ scenario: SampleScenario = .normal, delay: Duration = .milliseconds(600)) -> AppServices {
            AppServices(
                auth: SampleAuthenticator(),
                restaurants: SampleRestaurantService(scenario: scenario, delay: delay),
                lists: SampleListsService(),
                profiles: SampleProfileService(delay: delay),
                interactions: InteractionQueue(service: SampleInteractionsService()),
                location: LocationService(defaults: .standard),
                photos: PhotoLoader()
            )
        }
    }
#endif
