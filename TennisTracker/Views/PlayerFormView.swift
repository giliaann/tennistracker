import SwiftUI

// Form for adding a new player or editing an existing one.
// player == nil means we are adding a new player.
struct PlayerFormView: View {
    var viewModel: PlayersViewModel
    var player: Player?
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var phoneNumber = ""
    @State private var locations: [String] = []
    @State private var newLocation = ""   // text typed in the "Location" field
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Player") {
                    TextField("Full name", text: $name)
                    TextField("Phone number", text: $phoneNumber)
                }

                Section("Locations") {
                    ForEach(locations.indices, id: \.self) { index in
                        Text(locations[index])
                            .accessibilityLabel("Location")
                            .accessibilityValue(locations[index])
                    }
                    .onDelete { indexes in
                        locations.remove(atOffsets: indexes)
                    }

                    HStack {
                        TextField("Location", text: $newLocation)
                            .accessibilityLabel("New location")
                        Button("Add") {
                            addLocation()
                        }
                        .disabled(newLocation.isEmpty)
                        .accessibilityLabel("Add location")
                    }
                }

                Section("Description") {
                    TextField("Player description", text: $notes, axis: .vertical)
                        .accessibilityLabel("Description")
                        .lineLimit(3...10)
                }
            }
            .navigationTitle(player == nil ? "New player" : "Edit player")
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
                    .disabled(name.isEmpty)
                }
            }
            .onAppear {
                // When editing, fill the fields with the current data
                if let player = player {
                    name = player.name
                    phoneNumber = player.phoneNumber
                    locations = player.locations
                    notes = player.notes
                }
            }
        }
    }

    func addLocation() {
        locations.append(newLocation)
        newLocation = ""
    }

    func save() {
        // Keep a location that was typed but not added with the "Add" button
        if !newLocation.isEmpty {
            addLocation()
        }

        if var editedPlayer = player {
            editedPlayer.name = name
            editedPlayer.phoneNumber = phoneNumber
            editedPlayer.locations = locations
            editedPlayer.notes = notes
            viewModel.updatePlayer(player: editedPlayer)
        } else {
            viewModel.addPlayer(name: name, phoneNumber: phoneNumber, locations: locations, notes: notes)
        }
        dismiss()
    }
}

#Preview {
    PlayerFormView(viewModel: PlayersViewModel())
}
