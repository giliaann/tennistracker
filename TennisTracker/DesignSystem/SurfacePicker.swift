import SwiftUI

// Picker for choosing one surface from the closed list; "None" means no surface
struct SurfacePicker: View {
    @Binding var selectedSurface: Surface?

    var body: some View {
        Picker("Surface", selection: $selectedSurface) {
            Text("None").tag(nil as Surface?)
            ForEach(Surface.allCases, id: \.self) { surface in
                Text(surface.rawValue).tag(Optional(surface))
            }
        }
    }
}

#Preview {
    Form {
        SurfacePicker(selectedSurface: .constant(.clay))
    }
}
