import SwiftUI
import Combine

@MainActor
class SettingsViewModel: ObservableObject {
    @AppStorage("dailyReminder") var dailyReminder: Bool = false
    @AppStorage("selectedTheme") var selectedTheme: String = "Sistem"
    @AppStorage("reminderHour") var reminderHour: Int = 0       // 🕒 Saat
    @AppStorage("reminderMinute") var reminderMinute: Int = 0   // 🕒 Dakika
    
    func applyTheme() -> ColorScheme? {
        switch selectedTheme {
        case "Açık": return .light
        case "Koyu": return .dark
        default: return nil
        }
    }
    
    // 🕐 Kullanıcıya gösterilecek varsayılan tarih objesi (DatePicker için)
    var reminderDate: Date {
        get {
            var components = DateComponents()
            components.hour = reminderHour
            components.minute = reminderMinute
            return Calendar.current.date(from: components) ?? Date()
        }
        set {
            let components = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            reminderHour = components.hour ?? 0
            reminderMinute = components.minute ?? 0
        }
    }
}
