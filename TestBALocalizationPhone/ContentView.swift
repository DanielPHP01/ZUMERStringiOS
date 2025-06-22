import SwiftUI

struct ContentView: View {
    @StateObject private var languageManager = LanguageManager.shared
    @State private var stringsUpdated = false

    var body: some View {
        VStack(spacing: 20) {
            Text("welcome_message")
                .font(.largeTitle)
                .onAppear { print("Displayed welcome_message: \(LocalizedStringKey("welcome_message"))") }
            Text("sample_text")
                .font(.title2)
                .onAppear { print("Displayed sample_text: \(NSLocalizedString("sample_text", comment: ""))") }
            Text("send_button")
                .font(.title3)
                .onAppear { print("Displayed send_button: \(LocalizedStringKey("send_button", comment: ""))") }
            HStack {
                Button("russian") {
                    languageManager.setLanguage("ru")
                }
                Button("kyrgyz") {
                    languageManager.setLanguage("ky-KG")
                }
            }
        }
        .environment(\.locale, Locale(identifier: languageManager.currentLanguageCode))
        .onReceive(NotificationCenter.default.publisher(for: .stringsDidChange)) { _ in
            stringsUpdated.toggle()
            print("Strings updated, refreshing UI")
        }
        .id(stringsUpdated)
    }
}

#Preview {
    ContentView()
}
