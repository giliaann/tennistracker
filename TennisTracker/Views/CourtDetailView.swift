import SwiftUI

// Details of a single court with edit and delete buttons.
// It is shown in the sheet that slides up after tapping a court on the map.
// The court is read from the ViewModel, so the screen shows the data after editing.
struct CourtDetailView: View {
    var viewModel: CourtsViewModel
    var matchesViewModel: MatchesViewModel
    var plannedMatchesViewModel: PlannedMatchesViewModel
    var courtId: UUID
    @Environment(\.dismiss) private var dismiss
    @State private var showEditCourt = false
    @State private var showDeleteConfirmation = false
    @State private var showCannotDeleteAlert = false

    // A court can be deleted only when there are no played or planned matches on it
    var canDelete: Bool {
        if matchesViewModel.hasMatches(courtId: courtId) {
            return false
        }
        if plannedMatchesViewModel.hasPlannedMatches(courtId: courtId) {
            return false
        }
        return true
    }

    var body: some View {
        if let court = viewModel.findCourt(id: courtId) {
            List {
                if !court.surfaces.isEmpty {
                    Section("Surfaces") {
                        ScrollView(.horizontal) {
                            HStack {
                                ForEach(court.surfaces, id: \.self) { surface in
                                    SurfaceTag(surface: surface)
                                }
                            }
                        }
                        // VoiceOver reads all surfaces as one item: "Surfaces, Clay, Hard"
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("Surfaces")
                        .accessibilityValue(court.surfaces.map { $0.rawValue }.joined(separator: ", "))
                    }
                }

                Section("Description") {
                    ValueOrNoneText(label: "Description", text: court.notes)
                }
            }
            .navigationTitle(court.name)
            .toolbar {
                Button("Delete") {
                    if canDelete {
                        showDeleteConfirmation = true
                    } else {
                        showCannotDeleteAlert = true
                    }
                }
                Button("Edit") {
                    showEditCourt = true
                }
            }
            .sheet(isPresented: $showEditCourt) {
                CourtFormView(viewModel: viewModel, court: court)
            }
            .alert("Delete \(court.name)?", isPresented: $showDeleteConfirmation) {
                Button("Delete", role: .destructive) {
                    viewModel.deleteCourt(id: courtId)
                    dismiss()
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("This cannot be undone.")
            }
            .alert("Cannot delete court", isPresented: $showCannotDeleteAlert) {
                Button("OK") { }
            } message: {
                Text("Delete all played and planned matches on \(court.name) first.")
            }
        }
    }
}

#Preview {
    let viewModel = CourtsViewModel()
    NavigationStack {
        CourtDetailView(viewModel: viewModel,
                        matchesViewModel: MatchesViewModel(),
                        plannedMatchesViewModel: PlannedMatchesViewModel(),
                        courtId: viewModel.courts[0].id)
    }
}
