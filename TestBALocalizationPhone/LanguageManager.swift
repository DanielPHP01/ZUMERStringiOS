import Foundation
import Combine
import SwiftUI
import os.log


class LanguageManager: ObservableObject {
    static let shared = LanguageManager()
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "com.app", category: "LanguageManager")
    @Published var locale: Locale
    @Published private(set) var currentLanguageCode: String
    
    var currentLanguageCodeWithoutLocalization: String {
        currentLanguageCode
    }
    
    var currentBundle: Bundle {
        let bundle = Bundle.main
        if let path = bundle.path(forResource: currentLanguageCode, ofType: "lproj"),
           let languageBundle = Bundle(path: path) {
            logger.debug("Loaded bundle for language: \(self.currentLanguageCode, privacy: .public) at path: \(path, privacy: .public)")
            return languageBundle
        }
        logger.error("Failed to load bundle for language: \(self.currentLanguageCode, privacy: .public). Falling back to main bundle.")
        return bundle
    }
    
    func localizedString(forKey key: String, comment: String = "") -> String {
        let result = NSLocalizedString(key, bundle: currentBundle, comment: comment)
        if result == key {
            logger.warning("No translation for key: \(key, privacy: .public) in language: \(self.currentLanguageCode, privacy: .public). Returning key.")
        } else {
            logger.debug("Translated key: \(key, privacy: .public) to: \(result, privacy: .public) in language: \(self.currentLanguageCode, privacy: .public)")
        }
        return result
    }
    
    func setLanguage(_ languageCode: String) {
        let supportedLanguages = ["ru", "ky-KG"]
        let validLanguage = supportedLanguages.contains(languageCode) ? languageCode : "ru"
        logger.info("Setting language to: \(validLanguage, privacy: .public). Supported languages: \(supportedLanguages, privacy: .public)")
        
        if currentLanguageCode != validLanguage {
            locale = Locale(identifier: validLanguage)
            currentLanguageCode = validLanguage
            UserDefaults.standard.set(validLanguage, forKey: "selectedLanguage")
            logger.info("Language changed to: \(validLanguage, privacy: .public). Saved to UserDefaults: \(UserDefaults.standard.string(forKey: "selectedLanguage") ?? "none", privacy: .public)")
        } else {
            logger.debug("Language \(validLanguage, privacy: .public) already set, no change needed.")
        }
    }
    
    private init() {
        if let savedLanguage = UserDefaults.standard.string(forKey: "selectedLanguage") {
            logger.info("Loaded saved language: \(savedLanguage, privacy: .public)")
            self.currentLanguageCode = savedLanguage
            self.locale = Locale(identifier: savedLanguage)
        } else {
            logger.info("No saved language found, defaulting to ru")
            self.currentLanguageCode = "ru"
            self.locale = Locale(identifier: "ru")
            UserDefaults.standard.set("ru", forKey: "selectedLanguage")
        }
    }
}
