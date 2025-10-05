import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var quoteVM: QuoteViewModel
    @StateObject private var settingsVM = SettingsViewModel()
    
    var body: some View {
        NavigationStack {
            Form {
                // 📣 Bildirim Ayarı
                Section("📣 Bildirimler") {
                    Toggle("Günlük hatırlatma bildirimi", isOn: $settingsVM.dailyReminder)
                        .onChange(of: settingsVM.dailyReminder) { newValue in
                            if newValue {
                                quoteVM.scheduleDailyNotification()
                                print("📬 Bildirim Açık")
                            } else {
                                quoteVM.cancelDailyNotification()
                                print("📪 Bildirim Kapalı")
                            }
                        }
                    
                    // 🕐 Hatırlatma Zamanı Seçici
                    if settingsVM.dailyReminder {
                        DatePicker(
                            "Hatırlatma Zamanı",
                            selection: Binding(
                                get: { settingsVM.reminderDate },
                                set: { newDate in
                                    settingsVM.reminderDate = newDate
                                    // Yeni saat seçilince bildirim yeniden planla
                                    quoteVM.scheduleDailyNotification()
                                }
                            ),
                            displayedComponents: .hourAndMinute
                        )
                        .datePickerStyle(.compact)
                    }
                }
                
                // 🌙 Tema Ayarı
                Section("🌙 Görünüm") {
                    Picker("Tema", selection: $settingsVM.selectedTheme) {
                        Text("Açık").tag("Açık")
                        Text("Koyu").tag("Koyu")
                        Text("Sistem").tag("Sistem")
                    }
                    .pickerStyle(.segmented)
                }
                
                // ℹ️ Hakkında
                Section("ℹ️ Uygulama Hakkında") {
                    Text("DailyQuotes v1.0")
                    Text("SwiftUI ile geliştirilmiştir 🚀")
                }
            }
            .navigationTitle("Ayarlar ⚙️")
        }
        .preferredColorScheme(settingsVM.applyTheme())
    }
}


#Preview {
    SettingsView()
        .environmentObject(QuoteViewModel())
}
