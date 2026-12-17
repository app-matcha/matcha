//
//  ExploreMap.swift
//  Matcha
//

import MapKit
import SwiftUI

struct ExploreMap: View {
    static let lisbon = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 38.7167, longitude: -9.1450),
        span: MKCoordinateSpan(latitudeDelta: 0.06, longitudeDelta: 0.06)
    )

    /// Only places with a coordinate.
    let pins: [ListPlace]
    @Binding var position: MapCameraPosition
    let onOpen: (ListPlace) -> Void

    var body: some View {
        Map(position: $position) {
            ForEach(pins) { place in
                Annotation(place.name, coordinate: place.coordinate ?? Self.lisbon.center, anchor: .center) {
                    PlacePin(place: place) { onOpen(place) }
                }
                .annotationTitles(.hidden)
            }
            UserAnnotation()
        }
        .mapControls {
            MapUserLocationButton()
        }
    }
}

#Preview("Light") {
    @Previewable @State var position = MapCameraPosition.region(ExploreMap.lisbon)
    ExploreMap(pins: SampleData.lists[1].places, position: $position) { _ in }
}
