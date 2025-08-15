import Foundation

enum AppDefaults {
    static let globalHotKey = "⌃⌥⌘S"
    static let maxPasteSize = 512
    static let pasteDelayMs = 100
    static let maxFileSizeBytes = 1_500_000 // 1.5MB
    static let previewSizePixels = 256
    static let pasteSizePixels = 512
    
    // V2 defaults
    static let animatedGifEnabled = false
    static let animatedApngEnabled = false
    static let staticFallbackEnabled = true
    
    // Cache settings
    static let maxCacheFiles = 10000
    static let cachePruneAfterDays = 30
    
    // UI settings
    static let pickerWindowWidth: CGFloat = 480
    static let pickerWindowHeight: CGFloat = 320
    static let gridItemSize: CGFloat = 64
    static let gridSpacing: CGFloat = 8
}

enum AppProfiles {
    static let defaultProfile = AppProfile(
        bundleId: "default",
        pasteMethod: .clipboard,
        pasteDelayMs: AppDefaults.pasteDelayMs,
        animatedPolicy: .staticFallback
    )
    
    static let commonProfiles = [
        AppProfile(bundleId: "com.discord.Discord", pasteMethod: .clipboard, pasteDelayMs: 150, animatedPolicy: .preferGif),
        AppProfile(bundleId: "com.tinyspeck.slackmacgap", pasteMethod: .clipboard, pasteDelayMs: 200, animatedPolicy: .preferGif),
        AppProfile(bundleId: "com.apple.iChat", pasteMethod: .clipboard, pasteDelayMs: 100, animatedPolicy: .preferApng),
        AppProfile(bundleId: "com.google.Chrome", pasteMethod: .clipboard, pasteDelayMs: 100, animatedPolicy: .preferGif),
        AppProfile(bundleId: "com.apple.Safari", pasteMethod: .clipboard, pasteDelayMs: 100, animatedPolicy: .preferGif)
    ]
}