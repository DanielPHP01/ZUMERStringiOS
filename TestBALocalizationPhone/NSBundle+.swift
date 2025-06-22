import Foundation
import SwiftUI

extension Bundle {
    static var dynamicTranslations: [String: [String: String]] = [:]
    static var originalLocalizedString: ((Bundle, String, String?, String?) -> String)?

    @objc func swizzledLocalizedString(forKey key: String, value: String?, table tableName: String?) -> String {
        if key.hasPrefix("KEYSHORTCUT") {
            print("Системный ключ: \(key), используем оригинальную реализацию")
            return Bundle.originalLocalizedString?(self, key, value, tableName) ?? key
        }

        print("SwizzledLocalizedString вызван для ключа: \(key)")

        let currentLanguage = LanguageManager.shared.currentLanguageCodeWithoutLocalization
        if let translations = Bundle.dynamicTranslations[currentLanguage],
           let dynamicTranslation = translations[key] {
            print("Найден динамический перевод для ключа: \(key) на языке: \(currentLanguage)")
            return dynamicTranslation
        }

        print("Нет динамического перевода для ключа \(key), используем оригинальную реализацию")
        let currentBundle = LanguageManager.shared.currentBundle
        return Bundle.originalLocalizedString?(currentBundle, key, value, tableName) ?? key
    }

    static func swizzleLocalizedString() {
        let originalSelector = #selector(localizedString(forKey:value:table:))
        let swizzledSelector = #selector(swizzledLocalizedString(forKey:value:table:))
        
        guard let originalMethod = class_getInstanceMethod(Bundle.self, originalSelector),
              let swizzledMethod = class_getInstanceMethod(Bundle.self, swizzledSelector) else {
            print("Ошибка swizzling")
            return
        }
        
        let originalImp = method_getImplementation(originalMethod)
        Bundle.originalLocalizedString = { (bundle, key, value, table) in
            typealias OriginalSignature = @convention(c) (AnyObject, Selector, String, String?, String?) -> String
            let originalFunc = unsafeBitCast(originalImp, to: OriginalSignature.self)
            return originalFunc(bundle, originalSelector, key, value, table)
        }
        
        print("Swizzling выполнен успешно")
        method_exchangeImplementations(originalMethod, swizzledMethod)
    }
}

extension LocalizedStringKey {
    var stringValue: String {
        let mirror = Mirror(reflecting: self)
        if let key = mirror.children.first(where: { $0.label == "key" })?.value as? String {
            return LanguageManager.shared.localizedString(forKey: key)
        }
        return ""
    }
}

extension Text {
    init(_ key: LocalizedStringKey) {
        self.init(key.stringValue)
    }
}
