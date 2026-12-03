import SwiftUI

// Picker for choosing a court; "Choose" means no court is chosen yet
struct CourtPicker: View {
    var courts: [TennisCourt]
    @Binding var selectedCourtId: UUID?

    var body: some View {
        Picker("Court", selection: $selectedCourtId) {
            Text("Choose").tag(nil as UUID?)
            ForEach(courts) { court in
                Text(court.name).tag(Optional(court.id))
            }
        }
    }
}

#Preview {
    Form {
        CourtPicker(courts: CourtsViewModel().courts, selectedCourtId: .constant(nil))
    }
}
