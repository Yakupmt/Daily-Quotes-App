import Foundation
import UserNotifications
import SwiftUI

class NotificationManager {
    static let shared = NotificationManager()
    
    private init() {}
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("📬 Bildirim izni verildi")
            } else {
                print("📪 Bildirim izni reddedildi")
            }
        }
    }
    
    /// Günlük bildirim planlar (kullanıcının seçtiği saate göre)
    func scheduleDailyQuoteNotification(quote: String) {
        // Önce eski bildirimleri temizle
        removeScheduledNotifications()
        
        let content = UNMutableNotificationContent()
        content.title = "Günün Sözü"
        content.body = quote
        content.sound = .default
        
        // 🔹 Kullanıcının seçtiği saati al
        let hour = UserDefaults.standard.integer(forKey: "reminderHour")
        let minute = UserDefaults.standard.integer(forKey: "reminderMinute")
        
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "dailyQuote", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("❌ Bildirim planlanamadı: \(error.localizedDescription)")
            } else {
                print("✅ Günlük bildirim planlandı (\(hour):\(String(format: "%02d", minute)))")
            }
        }
    }
    
    func removeScheduledNotifications() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["dailyQuote"])
    }
}
