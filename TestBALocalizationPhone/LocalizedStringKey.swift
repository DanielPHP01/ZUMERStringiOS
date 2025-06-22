import SwiftUI

extension LocalizedStringKey { init(_ key: String, comment: String = "") { self.init(NSLocalizedString(key, comment: comment)) } }

extension Text { init(_ key: String, comment: String = "") { let localizedString = NSLocalizedString(key, comment: comment); self.init(verbatim: localizedString) } }

extension Button where Label == Text { init(_ key: String, comment: String = "", action: @escaping () -> Void) { let localizedString = NSLocalizedString(key, comment: comment); self.init(action: action) { Text(verbatim: localizedString) } } }
