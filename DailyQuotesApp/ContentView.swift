import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = QuoteViewModel()
    
    var body: some View {
        TabView {
            QuoteView()
                .tabItem {
                    Label("Söz", systemImage: "quote.bubble")
                }
            
            FavoritesView()
                .tabItem {
                    Label("Favoriler", systemImage: "heart.fill")
                }
            
            SettingsView()
                .tabItem {
                    Label("Ayarlar", systemImage: "gearshape")
                }
        }
        .environmentObject(viewModel)
    }
}


#Preview {
    ContentView()
}
