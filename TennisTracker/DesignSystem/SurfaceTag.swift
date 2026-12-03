import SwiftUI

// A tag with the name of a surface, in the color of that surface
struct SurfaceTag: View {
    var surface: Surface

    var body: some View {
        Tag(text: surface.rawValue, color: AppColors.surfaceColor(surface: surface))
    }
}

#Preview {
    HStack {
        ForEach(Surface.allCases, id: \.self) { surface in
            SurfaceTag(surface: surface)
        }
    }
}
