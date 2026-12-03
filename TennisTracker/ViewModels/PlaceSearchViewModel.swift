import Foundation
import MapKit
import Observation

// Searches for places on the Apple map: cities, villages, addresses
// and points of interest (e.g. tennis clubs)
@Observable
class PlaceSearchViewModel {
    var results: [MKMapItem] = []
    var hasSearched = false

    func search(text: String) async {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = text
        request.resultTypes = [.address, .pointOfInterest]

        let search = MKLocalSearch(request: request)
        if let response = try? await search.start() {
            results = response.mapItems
        } else {
            results = []   // nothing found or no internet connection
        }
        hasSearched = true
    }
}
