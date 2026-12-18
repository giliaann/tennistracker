import SwiftUI
import MapKit

// Form for adding a new court or editing an existing one.
// court == nil means we are adding a new court.
// The place of the court is chosen by searching for it or by tapping the map.
struct CourtFormView: View {
    var viewModel: CourtsViewModel
    var court: TennisCourt?
    var startRegion: MKCoordinateRegion? = nil   // area shown on the main map
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var notes = ""
    @State private var surfaces: [Surface] = []
    @State private var selectedCoordinate: CLLocationCoordinate2D?
    @State private var position: MapCameraPosition = .automatic
    @State private var showSearch = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Court") {
                    TextField("Name", text: $name)
                    TextField("Description", text: $notes, axis: .vertical)
                        .lineLimit(3...10)
                }

                Section("Surfaces") {
                    ForEach(Surface.allCases, id: \.self) { surface in
                        Button {
                            toggleSurface(surface: surface)
                        } label: {
                            HStack {
                                SurfaceTag(surface: surface)
                                Spacer()
                                if surfaces.contains(surface) {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                        // VoiceOver: label "Clay surface", value "Selected" (instead of reading the checkmark)
                        .accessibilityLabel("\(surface.rawValue) surface")
                        .accessibilityValue(surfaces.contains(surface) ? "Selected" : "Not selected")
                    }
                }

                Section {
                    Button("Search for a place", systemImage: "magnifyingglass") {
                        showSearch = true
                    }

                    MapReader { proxy in
                        Map(position: $position) {
                            if let coordinate = selectedCoordinate {
                                Marker(name, systemImage: "tennisball", coordinate: coordinate)
                            }
                        }
                        .onTapGesture { tapPoint in
                            // Change the tapped point on the screen into map coordinates
                            if let coordinate = proxy.convert(tapPoint, from: .local) {
                                selectedCoordinate = coordinate
                            }
                        }
                    }
                    .frame(height: 300)
                } header: {
                    Text("Location")
                } footer: {
                    Text("Search for a place or tap the map to place the court.")
                }
            }
            .navigationTitle(court == nil ? "New court" : "Edit court")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                    .disabled(name.isEmpty || selectedCoordinate == nil)
                }
            }
            .onAppear {
                fillForm()
            }
            .sheet(isPresented: $showSearch) {
                PlaceSearchView { item in
                    // Move the map to the found place and put the court there
                    position = .item(item)
                    selectedCoordinate = item.location.coordinate
                }
            }
        }
    }

    // When editing, fill the fields with the current data.
    // The map starts at the edited court, for a new court at the area
    // shown on the main map (or in Warsaw, if that area is not known).
    func fillForm() {
        if let court = court {
            name = court.name
            notes = court.notes
            surfaces = court.surfaces
            selectedCoordinate = court.coordinate
            position = .region(MKCoordinateRegion(center: court.coordinate,
                                                  latitudinalMeters: 5000, longitudinalMeters: 5000))
        } else if let region = startRegion {
            position = .region(region)
        } else {
            let warsaw = CLLocationCoordinate2D(latitude: 52.2297, longitude: 21.0122)
            position = .region(MKCoordinateRegion(center: warsaw,
                                                  latitudinalMeters: 5000, longitudinalMeters: 5000))
        }
    }

    // Tapping a surface selects it, tapping it again removes it
    func toggleSurface(surface: Surface) {
        if let index = surfaces.firstIndex(of: surface) {
            surfaces.remove(at: index)
        } else {
            surfaces.append(surface)
        }
    }

    func save() {
        if let coordinate = selectedCoordinate {
            if var editedCourt = court {
                editedCourt.name = name
                editedCourt.notes = notes
                editedCourt.surfaces = surfaces
                editedCourt.latitude = coordinate.latitude
                editedCourt.longitude = coordinate.longitude
                viewModel.updateCourt(court: editedCourt)
            } else {
                viewModel.addCourt(name: name, notes: notes, surfaces: surfaces,
                                   latitude: coordinate.latitude, longitude: coordinate.longitude)
            }
            dismiss()
        }
    }
}

#Preview {
    CourtFormView(viewModel: CourtsViewModel())
}
