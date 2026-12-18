//
//  AppServices.swift
//  Matcha
//

import Auth
import Foundation
import Observation

/// Every service the screens use, made once by `MatchaApp` and handed down through the environment.
/// Debug builds and previews can swap in `AppServices.sample(_:)`.
@Observable
final class AppServices {
    let auth: any Authenticator
    let restaurants: any RestaurantService
    let lists: any ListsService
    let profiles: any ProfileService
    let interactions: InteractionQueue
    let location: LocationService
    let photos: PhotoLoader

    init(
        auth: any Authenticator,
        restaurants: any RestaurantService,
        lists: any ListsService,
        profiles: any ProfileService,
        interactions: InteractionQueue,
        location: LocationService,
        photos: PhotoLoader
    ) {
        self.auth = auth
        self.restaurants = restaurants
        self.lists = lists
        self.profiles = profiles
        self.interactions = interactions
        self.location = location
        self.photos = photos
    }

    /// The services that talk to Supabase and the backend at `backendURL`.
    static func live(backendURL: URL, defaults: UserDefaults) -> AppServices {
        guard let supabaseURL = URL(string: Constants.supabaseURL)?.appending(path: "auth/v1") else {
            // Unrecoverable: a typo in Constants.
            fatalError("Constants.supabaseURL is not a valid URL")
        }
        let client = AuthClient(
            url: supabaseURL,
            headers: ["apikey": Constants.supabasePublishableKey],
            localStorage: KeychainLocalStorage(),
            emitLocalSessionAsInitialSession: true
        )
        let auth = AuthService(client: client, backendURL: backendURL, urlSession: .shared)
        let api = APIClient(baseURL: backendURL, session: .shared, credentials: auth)
        let cache = RestaurantCache()
        return AppServices(
            auth: auth,
            restaurants: LiveRestaurantService(api: api, cache: cache),
            lists: LiveListsService(api: api, cache: cache),
            profiles: LiveProfileService(api: api),
            interactions: InteractionQueue(service: LiveInteractionsService(api: api)),
            location: LocationService(defaults: defaults),
            photos: PhotoLoader()
        )
    }
}
