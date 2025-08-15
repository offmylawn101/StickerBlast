import Foundation
import Logging

class SettingsStore: ObservableObject {
    @Published var globalHotKey: String = "⌃⌥⌘S"
    @Published var maxPasteSize: Int = 512
    @Published var pasteDelayMs: Int = 100
    @Published var animatedGifEnabled: Bool = false // V2
    @Published var animatedApngEnabled: Bool = false // V2
    @Published var staticFallbackEnabled: Bool = true
    
    private let logger = Logger(label: "SettingsStore")
    private let userDefaults = UserDefaults.standard
    
    init() {
        loadSettings()
    }
    
    private func loadSettings() {
        globalHotKey = userDefaults.string(forKey: "GlobalHotKey") ?? "⌃⌥⌘S"
        maxPasteSize = userDefaults.integer(forKey: "MaxPasteSize") == 0 ? 512 : userDefaults.integer(forKey: "MaxPasteSize")
        pasteDelayMs = userDefaults.integer(forKey: "PasteDelayMs") == 0 ? 100 : userDefaults.integer(forKey: "PasteDelayMs")
        animatedGifEnabled = userDefaults.bool(forKey: "AnimatedGifEnabled")
        animatedApngEnabled = userDefaults.bool(forKey: "AnimatedApngEnabled") 
        staticFallbackEnabled = userDefaults.bool(forKey: "StaticFallbackEnabled")
        
        logger.info("Settings loaded")
    }
    
    func save() {
        userDefaults.set(globalHotKey, forKey: "GlobalHotKey")
        userDefaults.set(maxPasteSize, forKey: "MaxPasteSize")
        userDefaults.set(pasteDelayMs, forKey: "PasteDelayMs")
        userDefaults.set(animatedGifEnabled, forKey: "AnimatedGifEnabled")
        userDefaults.set(animatedApngEnabled, forKey: "AnimatedApngEnabled")
        userDefaults.set(staticFallbackEnabled, forKey: "StaticFallbackEnabled")
        
        logger.info("Settings saved")
    }
}