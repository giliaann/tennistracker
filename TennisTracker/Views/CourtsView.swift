import SwiftUI
import MapKit

// Full screen map with all courts.
// Tapping a court shows its details in a sheet sliding up from the bottom.
struct CourtsView: View {
    var viewModel: CourtsViewModel
    var matchesViewModel: MatchesViewModel
    var plannedMatchesViewModel: PlannedMatchesViewModel

    @State private var position: MapCameraPosition = .automatic   // shows all courts at start
    @State private var visibleRegion: MKCoordinateRegion?          // area the map shows right now
    @State private var selectedCourtId: UUID?                     // court tapped on the map
    @State private var showCourtDetail = false
    @State private var showSearch = false
    @State private var showAddCourt = false

    var body: some View {
        NavigationStack {
            Map(position: $position, selection: $selectedCourtId) {
                ForEach(viewModel.courts) { court in
                    Marker(court.name, systemImage: "tennisball", coordinate: court.coordinate)
                        .tag(court.id)
                }
            }
            // Remember the shown area, so the form for a new court can start there
            .onMapCameraChange { context in
                visibleRegion = context.region
            }
            .toolbar {
                Button("Search", systemImage: "magnifyingglass") {
                    showSearch = true
                }
                Button("Add", systemImage: "plus") {
                    showAddCourt = true
                }
            }
            // Show the details when a court is tapped, hide them when the map is tapped elsewhere
            .onChange(of: selectedCourtId) {
                showCourtDetail = selectedCourtId != nil
            }
            .sheet(isPresented: $showCourtDetail, onDismiss: {
                selectedCourtId = nil
            }) {
                if let courtId = selectedCourtId {
                    NavigationStack {
                        CourtDetailView(viewModel: viewModel,
                                        matchesViewModel: matchesViewModel,
                                        plannedMatchesViewModel: plannedMatchesViewModel,
                                        courtId: courtId)
                    }
                    .presentationDetents([.medium, .large])
                    // The map stays usable behind the half-open sheet, so another court can be tapped
                    .presentationBackgroundInteraction(.enabled(upThrough: .medium))
                }
            }
            .sheet(isPresented: $showSearch) {
                PlaceSearchView { item in
                    position = .item(item)   // move the map to the chosen place
                }
            }
            .sheet(isPresented: $showAddCourt) {
                CourtFormView(viewModel: viewModel, startRegion: visibleRegion)
            }
        }
    }
}

#Preview {
    CourtsView(viewModel: CourtsViewModel(),
               matchesViewModel: MatchesViewModel(),
               plannedMatchesViewModel: PlannedMatchesViewModel())
}
