import UIKit

class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Инициализация swizzling
        Bundle.swizzleLocalizedString()
        
        // Установка начального языка
        LanguageManager.shared.setLanguage(UserDefaults.standard.string(forKey: "selectedLanguage") ?? "ru")
        do {
                    StringManager.shared.setTranslations([
                        "ru": [
                            "welcome_message": "Привет, Дэн!",
                            "send_button": "Отправить",
                            "sample_text": "Туда-сюда и обратно!",
                            "russian": "Русский",
                            "kyrgyz": "Киргизский"
                        ],
                        "ky-KG": [
                            "welcome_message": "Салам, Дэн!",
                            "send_button": "",
                            "sample_text": "Барып-келүү!",
                            "russian": "Орусча",
                            "kyrgyz":"Кыргызча"
                        ]
                    ])
        } catch {
            
        }

        
        // Синхронизация Bundle.dynamicTranslations с StringManager
        Bundle.dynamicTranslations = StringManager.shared.loadTranslations() ?? [:]
        print("Bundle.dynamicTranslations updated: \(Bundle.dynamicTranslations)")
        
        return true
    }
}

extension StringManager {
    func loadTranslations() -> [String: [String: String]]? {
        return loadCachedTranslations()
    }
}
