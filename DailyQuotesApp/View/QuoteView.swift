import SwiftUI

struct QuoteView: View {
    @EnvironmentObject var viewModel: QuoteViewModel
    @State private var animateQuote = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // 🌈 Arka plan gradient
                LinearGradient(
                    colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.3)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack {
                    Spacer()
                    
                    // 📝 Söz ve Yazar
                    if let quote = viewModel.currentQuote {
                        VStack {
                            Text("\"\(quote.text)\"")
                                .font(.title2)
                                .multilineTextAlignment(.center)
                                .padding()
                            
                            HStack {
                                Spacer()
                                Text("- \(quote.author)")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                                    .padding(.trailing)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .background(.ultraThinMaterial)
                        .cornerRadius(25)
                        .shadow(radius: 10)
                        .padding(.horizontal)
                        .scaleEffect(animateQuote ? 1.05 : 1.0)
                        .animation(.spring(response: 0.4, dampingFraction: 0.6), value: animateQuote)
                    } else {
                        ProgressView("Söz yükleniyor...")
                            .foregroundColor(.primary)
                    }
                    
                    Spacer()
                    
                    // ⬇️ Alt Butonlar
                    if let quote = viewModel.currentQuote {
                        HStack(spacing: 20) {
                            Button {
                                viewModel.showRandomQuote()
                                withAnimation {
                                    animateQuote.toggle()
                                }
                            } label: {
                                HStack {
                                    Image(systemName: "arrow.triangle.2.circlepath")
                                    Text("Yeni Söz")
                                }
                                .font(.footnote)
                                .frame(maxWidth: .infinity)
                                .padding()
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.blue)
                            
                            Button {
                                viewModel.toggleFavorite(quote)
                                withAnimation {
                                    animateQuote.toggle()
                                }
                            } label: {
                                HStack {
                                    Image(systemName: viewModel.isFavorite(quote) ? "heart.fill" : "heart")
                                    Text(viewModel.isFavorite(quote) ? "Favoriden Çıkar" : "Favoriye Ekle")
                                }
                                .font(.footnote)
                                .frame(maxWidth: .infinity)
                                .padding()
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(viewModel.isFavorite(quote) ? .red : .purple)
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationTitle("Günün Sözü")
        }
    }
}

#Preview {
    QuoteView()
        .environmentObject(QuoteViewModel())
}
