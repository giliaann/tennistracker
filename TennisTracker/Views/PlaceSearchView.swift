import SwiftUI
import MapKit

// Screen for searching places on the map.
// After choosing a place, onSelect is called with it and the screen closes.
struct PlaceSearchView: View {
    var onSelect: (MKMapItem) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = PlaceSearchViewModel()
    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            List(viewModel.results, id: \.self) { item in
                Button {
                    onSelect(item)
                    dismiss()
                } label: {
                    VStack(alignment: .leading) {
                        Text(item.name ?? "Unknown place")
                            .foregroundStyle(.primary)
                        if let address = item.address {
                            Text(address.fullAddress)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .overlay {
                if viewModel.results.isEmpty {
                    if viewModel.hasSearched {
                        ContentUnavailableView.search(text: searchText)
                    } else {
                        ContentUnavailableView("Search for a place",
                                               systemImage: "magnifyingglass",
                                               description: Text("For example a city, a village or a tennis club"))
                    }
                }
            }
            .navigationTitle("Search")
            .searchable(text: $searchText, prompt: "City, village, address")
            .onSubmit(of: .search) {
                Task {
                    await viewModel.search(text: searchText)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    PlaceSearchView { item in
        print(item.name ?? "")
    }
}
