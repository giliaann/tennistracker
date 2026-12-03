import Foundation
import CoreLocation

// Model: a tennis court or indoor hall on the map
struct TennisCourt: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var notes: String       // description of the court
    var surfaces: [Surface] // surfaces available at this place
    var latitude: Double
    var longitude: Double

    // Coordinates in the format the map needs
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
