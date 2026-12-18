//
//  SampleData+ListRestaurants.swift
//  Matcha
//

#if DEBUG
    import Foundation

    extension SampleData {
        /// The places on the sample lists, so their restaurant pages open without the backend.
        /// ListRestaurants.json holds them in the backend's restaurant detail shape, generated from the dataset repo's
        /// maps.csv and photos.csv. Places missing from the dataset carry only their name, cuisine and address.
        static let listRestaurants: [Restaurant] = decode([RestaurantDetailResponse].self, from: "ListRestaurants")
            .map(\.restaurant)

        /// A JSON fixture in the app bundle, decoded the way the API's answers are.
        static func decode<Value: Decodable>(_ type: Value.Type, from name: String) -> Value {
            guard let url = Bundle.main.url(forResource: name, withExtension: "json") else {
                fatalError("\(name).json is missing from the Debug app bundle")
            }
            do {
                return try JSONCoding.decoder().decode(type, from: Data(contentsOf: url))
            } catch {
                fatalError("\(name).json doesn't decode: \(error)")
            }
        }
    }
#endif
