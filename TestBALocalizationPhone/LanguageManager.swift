class LanguageManager: ObservableObject {
    @Published var locale: Locale = .current

    func setLanguage(_ languageCode: String) {
        UserDefaults.standard.set([languageCode], forKey: "AppleLanguages")
        UserDefaults.standard.synchronize()
        locale = Locale(identifier: languageCode)
    }
}