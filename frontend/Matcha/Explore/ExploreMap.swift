//
//  ExploreMap.swift
//  Matcha
//

import MapKit
import SwiftUI

struct ExploreMap: View {
    /// Only places with a coordinate.
    let pins: [ListPlace]
    @Binding var position: MapCameraPosition

    /// Lets a user location button outside the map control it.
    let scope: Namespace.ID
    let onOpen: (ListPlace) -> Void

    @AppStorage(Constants.useLocationOnKey) private var usesLocation = true

    var body: some View {
        Map(position: $position, scope: scope) {
            ForEach(pins) { place in
                Annotation(place.name, coordinate: place.coordinate ?? Self.lisbon.center, anchor: .center) {
                    PlacePin(place: place) { onOpen(place) }
                }
                .annotationTitles(.hidden)
            }
            if usesLocation {
                UserAnnotation()
            }
        }
    }

    static let lisbon = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 38.7167, longitude: -9.1450),
        span: MKCoordinateSpan(latitudeDelta: 0.06, longitudeDelta: 0.06)
    )
}

// NOTE: compared by its pins alone, so the annotations aren't rebuilt each time the screen around the map changes.
// The camera reaches the map through its binding, and `onOpen` only adds to the navigation path.
extension ExploreMap: Equatable {
    nonisolated static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.pins.map(\.id) == rhs.pins.map(\.id)
    }
}

#if DEBUG
    #Preview("Light") {
        @Previewable @State var position = MapCameraPosition.region(ExploreMap.lisbon)
        @Previewable @Namespace var scope
        ExploreMap(pins: SampleData.lists[1].places, position: $position, scope: scope, onOpen: NoAction.run)
    }
#endif
