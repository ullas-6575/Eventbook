import SwiftUI
import Foundation
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore

@main
@MainActor
struct EventBookApp: App {
    private let configured: Bool
    private let setupMessage: String

    init() {
        // The Lab scheme connects only to local emulators and needs no real credentials.
        let localMode = ProcessInfo.processInfo.environment["EVENTBOOK_EMULATOR"] == "1"
        if localMode {
            let options = FirebaseOptions(googleAppID: "1:1234567890:ios:1234567890abcdef", gcmSenderID: "1234567890")
            options.projectID = "demo-eventbook"
            options.apiKey = "AIzaSyDemoEventBook000000000000000000000"
            FirebaseApp.configure(options: options)
            Auth.auth().useEmulator(withHost: "127.0.0.1", port: 9099)
            let db = Firestore.firestore()
            db.useEmulator(withHost: "127.0.0.1", port: 8080)
            let settings = db.settings
            settings.cacheSettings = MemoryCacheSettings()
            db.settings = settings
            configured = true
            setupMessage = ""
        } else if let url = Bundle.main.url(forResource: "GoogleService-Info", withExtension: "plist"),
                  let data = try? Data(contentsOf: url),
                  let plist = (try? PropertyListSerialization.propertyList(from: data, options: [], format: nil)) as? [String: Any],
                  plist["EVENTBOOK_PLACEHOLDER"] == nil,
                  let appID = plist["GOOGLE_APP_ID"] as? String, !appID.isEmpty,
                  let projectID = plist["PROJECT_ID"] as? String, !projectID.isEmpty,
                  let apiKey = plist["API_KEY"] as? String, !apiKey.isEmpty,
                  let senderID = plist["GCM_SENDER_ID"] as? String, !senderID.isEmpty,
                  let bundleID = plist["BUNDLE_ID"] as? String, bundleID == Bundle.main.bundleIdentifier {
            FirebaseApp.configure()
            configured = true
            setupMessage = ""
        } else {
            configured = false
            setupMessage = "Replace EventBook/GoogleService-Info.plist with your Firebase file for com.eventbook.personal, then build and run again. See README.md."
        }
    }

    var body: some Scene {
        WindowGroup {
            if configured {
                RootView()
            } else {
                EmptyStateView(title: "Firebase setup required", icon: "gear", message: setupMessage)
            }
        }
    }
}

@MainActor
struct RootView: View {
    @StateObject private var auth = AuthViewModel()

    var body: some View {
        Group {
            if auth.isCheckingSession {
                ProgressView("Checking session…")
            } else if let account = auth.account {
                MainTabView(account: account, auth: auth)
                    .id(account.id)
            } else {
                LoginView(auth: auth)
            }
        }
        .tint(.indigo)
    }
}
