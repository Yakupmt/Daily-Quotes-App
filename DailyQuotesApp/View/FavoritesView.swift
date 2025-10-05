import SwiftUI

struct FavoritesView: View {
    @EnvironmentObject var viewModel: QuoteViewModel
    
    var body: some View {
        NavigationStack {
            if viewModel.favorites.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "heart.slash")
                        .font(.system(size: 50))
                        .foregroundColor(.gray)
                    Text("Henüz favori söz eklemedin 💭")
                        .foregroundColor(.secondary)
                }
                .navigationTitle("Favoriler")
            } else {
                List {
                    ForEach(viewModel.favorites) { quote in
                        VStack(alignment: .leading, spacing: 6) {
                            Text("\"\(quote.text!)\"")
                                .font(.body)
                            Text("- \(quote.author!)")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 5)
                    }
                    .onDelete { indexSet in
                        indexSet.forEach { index in
                            let favorite = viewModel.favorites[index]
                            viewModel.deleteFavorite(favorite)
                        }
                    }
                }
                .navigationTitle("Favoriler 💖")
            }
        }
    }
}


#Preview {
    FavoritesView()
}
