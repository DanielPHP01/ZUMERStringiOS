import Foundation

class StringManager {
    static let shared = StringManager()
    private var translations: [String: [String: String]] = [:]
    
    // Установка новых переводов
    func setTranslations(_ translations: [String: [String: String]]) {
        self.translations = translations
        saveTranslationsToCache()
        print("Translations set: \(translations)")
        NotificationCenter.default.post(name: .stringsDidChange, object: nil)
    }
    
    // Получение строки
    func getString(forKey key: String, language: String) -> String? {
        let string = translations[language]?[key]
        print("Requested string for key \(key), language \(language): \(string ?? "nil")")
        return string
    }
    
    // Установка строк для одного языка
    func putStrings(forLanguage language: String, strings: [String: String]) {
        translations[language] = strings
        saveTranslationsToCache()
        print("Strings set for language \(language): \(strings)")
        NotificationCenter.default.post(name: .stringsDidChange, object: nil)
    }
    
    // Загрузка переводов с сервера
    func fetchTranslationsFromServer(completion: @escaping () -> Void) {
        guard let url = URL(string: "https://example.com/translations") else {
            print("Invalid URL")
            completion()
            return
        }
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("Fetch error: \(error)")
                completion()
                return
            }
            guard let data = data else {
                print("No data received")
                completion()
                return
            }
            do {
                let translations = try JSONDecoder().decode([String: [String: String]].self, from: data)
                DispatchQueue.main.async {
                    self.setTranslations(translations)
                    completion()
                }
            } catch {
                print("Error decoding translations: \(error)")
                completion()
            }
        }.resume()
    }
    
    // Сохранение в UserDefaults
    private func saveTranslationsToCache() {
        UserDefaults.standard.set(translations, forKey: "cachedTranslations")
        print("Translations cached")
    }
    
    // Загрузка из кэша
    func loadCachedTranslations() -> [String: [String: String]]? {
        let cached = UserDefaults.standard.dictionary(forKey: "cachedTranslations") as? [String: [String: String]]
        print("Loaded cached translations: \(cached ?? [:])")
        return cached
    }
    
    private init() {
        if let cached = loadCachedTranslations() {
            translations = cached
        }
    }
}

extension Notification.Name {
    static let stringsDidChange = Notification.Name("stringsDidChange")
}
