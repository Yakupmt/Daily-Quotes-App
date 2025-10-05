import SwiftUI
import Combine
import CoreData
import UserNotifications

@MainActor
class QuoteViewModel: ObservableObject {
    @Published var quotes: [Quote] = []
    @Published var currentQuote: Quote?
    @Published var favorites: [FavoriteQuote] = []  // CoreData nesnesi
    
    private let context = CoreDataManager.shared.context
    
    init() {
        loadQuotes()
        fetchFavorites()
        currentQuote = quotes.randomElement()
        
        // Eğer kullanıcı daha önce bildirimleri açtıysa, uygulama açıldığında yeniden planla
        if UserDefaults.standard.bool(forKey: "dailyReminder") {
            scheduleDailyNotification()
        }
    }
    
    // MARK: - Sözler
    func loadQuotes() {
        quotes = [
            Quote(text: "Başarı, her gün tekrarlanan küçük çabaların toplamıdır.", author: "Robert Collier"),
            Quote(text: "Düşüncelerine dikkat et; sözlerin olur.", author: "Lao Tzu"),
            Quote(text: "Bugün, kalan hayatının ilk günüdür.", author: "Charles Dederich"),
            Quote(text: "Zaman, en değerli sermayendir.", author: "Benjamin Franklin"),
            Quote(text: "Kendine inandığında her şey mümkündür.", author: "Audrey Hepburn"),
            Quote(text: "Yavaş ilerlemekten korkma, yerinde saymaktan kork.", author: "Çin Atasözü"),
            Quote(text: "Küçük adımlar büyük değişimlerin başlangıcıdır.", author: "Anonim"),
            Quote(text: "Hayal etmek, başarının ilk adımıdır.", author: "John Dewey"),
            Quote(text: "Motivasyon seni başlatır, alışkanlık devam ettirir.", author: "Jim Ryun"),
            Quote(text: "Zorluklar karakterini inşa eder, pes etmek ise yıkar.", author: "Anonim"),
            Quote(text: "Yapabileceğine inan; yarısını zaten başardın.", author: "Theodore Roosevelt"),
            Quote(text: "Mükemmel zamanı bekleme, şu an başla.", author: "Anonim"),
            Quote(text: "Hedefin yoksa rüzgarın yönü seni ilgilendirmez.", author: "Seneca"),
            Quote(text: "Her başarısızlık, yeni bir başlangıç fırsatıdır.", author: "Henry Ford"),
            Quote(text: "Kendini başkalarıyla değil, dün olduğun kişiyle kıyasla.", author: "Anonim"),
            Quote(text: "Sadece düşünen değil, harekete geçen insanlar fark yaratır.", author: "Walt Disney"),
            Quote(text: "Zihnini değiştirirsen, dünyanı değiştirirsin.", author: "Norman Vincent Peale"),
            Quote(text: "Hayatta en büyük zafer, hiç düşmemek değil; her düştüğünde kalkabilmektir.", author: "Nelson Mandela"),
            Quote(text: "Başarısızlık, sadece yeniden başlama fırsatıdır; bu kez daha akıllıca.", author: "Henry Ford"),
            Quote(text: "Hayal edebildiğin her şey gerçektir.", author: "Pablo Picasso"),
            Quote(text: "Her gün biraz daha ilerle, fark etmeden zirveye ulaşırsın.", author: "Anonim"),
            Quote(text: "Kendine zaman ver, çiçekler bile bir gecede açmaz.", author: "Anonim"),
            Quote(text: "Gücün, devam etme kararında gizlidir.", author: "Anonim"),
            Quote(text: "Bugün yapabildiğini yarına bırakma.", author: "Benjamin Franklin"),
            Quote(text: "Mutluluk bir varış noktası değil, bir yolculuktur.", author: "Ralph Waldo Emerson"),
            Quote(text: "Sabır, başarının gizli anahtarıdır.", author: "Anonim"),
            Quote(text: "Hayat fırtınanın dinmesini beklemek değil, yağmurda dans etmeyi öğrenmektir.", author: "Vivian Greene"),
            Quote(text: "Zaman geçer, ama senin çaban iz bırakır.", author: "Anonim"),
            Quote(text: "Korkularını değil, hayallerini büyüt.", author: "Anonim"),
            Quote(text: "Başarının sırrı, başladığın işi bitirmektir.", author: "Anonim"),
            Quote(text: "Disiplin, hedeflerle sonuçlar arasındaki köprüdür.", author: "Jim Rohn"),
            Quote(text: "En karanlık geceler, en parlak yıldızları doğurur.", author: "Anonim"),
            Quote(text: "Güneş, her sabah yeniden doğuyorsa sen de yeniden başlayabilirsin.", author: "Anonim"),
            Quote(text: "Hedefine ulaşmak istiyorsan, bahanelerini geride bırak.", author: "Anonim"),
            Quote(text: "Düşmek başarısızlık değildir, kalkmamaktır.", author: "Anonim"),
            Quote(text: "Küçük bir ilerleme bile ilerlemedir.", author: "Anonim"),
            Quote(text: "Ne kadar yavaş gittiğin önemli değil, yeter ki durma.", author: "Konfüçyüs"),
            Quote(text: "Enerjini geçmişe değil, geleceğe yönlendir.", author: "Anonim"),
            Quote(text: "Gerçek değişim, konfor alanının dışında başlar.", author: "Roy T. Bennett"),
            Quote(text: "Hedefin büyükse, sabrın da büyük olmalı.", author: "Anonim"),
            Quote(text: "Her sabah yeni bir fırsat doğar; onu değerlendirip değerlendirmemek senin elinde.", author: "Anonim"),
            Quote(text: "Başlamak için mükemmel olmak zorunda değilsin, ama mükemmel olmak için başlamalısın.", author: "Zig Ziglar"),
            Quote(text: "Hayallerin seni korkutmuyorsa, yeterince büyük değiller.", author: "Ellen Johnson Sirleaf"),
            Quote(text: "Korkunun ötesinde özgürlük vardır.", author: "Anonim"),
            Quote(text: "Günün sonunda, denemediğin şeyler için pişman olursun.", author: "Lewis Carroll"),
            Quote(text: "Büyük işler, küçük adımlarla başlar.", author: "Lao Tzu"),
            Quote(text: "Bir gün değil, bugün başla.", author: "Anonim"),
            Quote(text: "Hiçbir şey değişmezse, hiçbir şey değişmez.", author: "Tony Robbins"),
            Quote(text: "Kaybetmekten korkarsan, kazanamazsın.", author: "Anonim"),
            Quote(text: "Dün seni durduran şey, yarın seni güçlendirebilir.", author: "Anonim"),
            Quote(text: "En uzun yolculuk bile tek bir adımla başlar.", author: "Lao Tzu"),
            Quote(text: "Kendine inan. Çünkü kimse senin yerine inanmayacak.", author: "Kobe Bryant"),
            Quote(text: "Zirveye ulaşmak istiyorsan, tırmanmayı göze al.", author: "Anonim"),
            Quote(text: "Başarı bir hedef değil, bir yaşam tarzıdır.", author: "John C. Maxwell"),
            Quote(text: "Her gün %1 daha iyi ol; yıl sonunda bambaşka biri olursun.", author: "James Clear"),
            Quote(text: "Bahaneler ilerlemeni engelleyen zincirlerdir.", author: "Anonim"),
            Quote(text: "Güç, zorluklara rağmen devam edebilme yeteneğidir.", author: "Anonim"),
            Quote(text: "Ne kadar ileri gidebileceğini ancak yola çıkarsan öğrenebilirsin.", author: "Anonim"),
            Quote(text: "Başarı, konfor alanının hemen dışında başlar.", author: "Neale Donald Walsch"),
            Quote(text: "Bugün bir şey değiştir, yarın hayatın değişsin.", author: "Anonim")
        ]
    }
    
    func showRandomQuote() {
        currentQuote = quotes.randomElement()
        
        // Eğer bildirim açıksa yeni söz için de planla
        if UserDefaults.standard.bool(forKey: "dailyReminder") {
            scheduleDailyNotification()
        }
    }
    
    // MARK: - Favoriler
    func toggleFavorite(_ quote: Quote) {
        let request: NSFetchRequest<FavoriteQuote> = FavoriteQuote.fetchRequest()
        request.predicate = NSPredicate(format: "text == %@ AND author == %@", quote.text, quote.author)
        
        do {
            let results = try context.fetch(request)
            if let existing = results.first {
                // Favori zaten varsa sil
                context.delete(existing)
            } else {
                // Yoksa ekle
                let newFavorite = FavoriteQuote(context: context)
                newFavorite.text = quote.text
                newFavorite.author = quote.author
            }
            try context.save()
            fetchFavorites()
        } catch {
            print("Favori ekleme/silme hatası: \(error.localizedDescription)")
        }
    }
    func deleteFavorite(_ favorite: FavoriteQuote) {
        context.delete(favorite)
        CoreDataManager.shared.save()
        fetchFavorites()
    }

    func isFavorite(_ quote: Quote) -> Bool {
        favorites.contains(where: { $0.text == quote.text && $0.author == quote.author })
    }
    
    func fetchFavorites() {
        let request: NSFetchRequest<FavoriteQuote> = FavoriteQuote.fetchRequest()
        do {
            favorites = try context.fetch(request)
        } catch {
            print("Favoriler alınamadı: \(error)")
        }
    }
    
    // MARK: - Günlük Bildirim
    func scheduleDailyNotification() {
        guard let quoteText = currentQuote?.text else { return }
        
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                center.removePendingNotificationRequests(withIdentifiers: ["dailyQuote"])
                
                let content = UNMutableNotificationContent()
                content.title = "Günün Sözü"
                content.body = quoteText
                content.sound = .default
                
                var dateComponents = DateComponents()
                dateComponents.hour = 0
                dateComponents.minute = 0
                
                let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
                
                let request = UNNotificationRequest(identifier: "dailyQuote", content: content, trigger: trigger)
                
                center.add(request) { error in
                    if let error = error {
                        print("❌ Bildirim planlanamadı: \(error.localizedDescription)")
                    } else {
                        print("✅ Günlük bildirim planlandı")
                    }
                }
            } else {
                print("📪 Bildirim izni verilmedi")
            }
        }
    }
    
    func cancelDailyNotification() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["dailyQuote"])
    }
}
