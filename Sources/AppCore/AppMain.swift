import SwiftUI
import Logging

@main
struct StickerBlastApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var settingsStore = SettingsStore()
    @StateObject private var telegramClient = TelegramClient()
    @StateObject private var stickerStore = StickerStore()
    
    init() {
        setupLogging()
    }
    
    var body: some Scene {
        Settings {
            SettingsView()
                .environmentObject(settingsStore)
                .environmentObject(telegramClient)
        }
        .commands {
            CommandGroup(replacing: .newItem) { }
        }
    }
    
    private func setupLogging() {
        LoggingSystem.bootstrap { label in
            var handler = StreamLogHandler.standardOutput(label: label)
            handler.logLevel = .info
            return handler
        }
    }
}

@MainActor
class AppState: ObservableObject {
    @Published var isFirstLaunch = true
    @Published var permissionsGranted = false
    @Published var loginComplete = false
    
    private let logger = Logger(label: "AppState")
    private var hotKeyMonitor: Any?
    
    init() {
        checkFirstLaunch()
        setupGlobalHotKey()
    }
    
    private func checkFirstLaunch() {
        isFirstLaunch = !UserDefaults.standard.bool(forKey: "HasLaunchedBefore")
        if isFirstLaunch {
            UserDefaults.standard.set(true, forKey: "HasLaunchedBefore")
        }
    }
    
    private func setupGlobalHotKey() {
        
    }
    
    func showPicker() {
        logger.info("Showing sticker picker")
        PickerWindow.shared.show()
    }
}