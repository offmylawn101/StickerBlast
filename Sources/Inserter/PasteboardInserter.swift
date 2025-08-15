import AppKit
import ApplicationServices
import Logging

class PasteboardInserter {
    static let shared = PasteboardInserter()
    
    private let logger = Logger(label: "PasteboardInserter")
    private let pasteboard = NSPasteboard.general
    
    private init() {}
    
    func insertSticker(_ sticker: Sticker) async {
        logger.info("Inserting sticker: \(sticker.id)")
        
        do {
            // Get the active app bundle ID for profiling
            let activeApp = getActiveApplication()
            let profile = getProfileForApp(activeApp?.bundleIdentifier)
            
            // Load the appropriate asset
            guard let imageData = loadStickerAsset(sticker, profile: profile) else {
                logger.error("Failed to load sticker asset for \(sticker.id)")
                await showInsertionError("Failed to load sticker")
                return
            }
            
            // Try clipboard insertion first
            let success = await insertViaClipboard(imageData, profile: profile)
            
            if !success {
                logger.warning("Clipboard insertion failed, showing drag proxy")
                await showDragProxy(imageData, sticker: sticker)
            } else {
                // Add to recents on successful insertion
                StickerStore().addToRecents(sticker.id, appBundleId: activeApp?.bundleIdentifier)
            }
            
        } catch {
            logger.error("Failed to insert sticker: \(error)")
            await showInsertionError("Failed to insert sticker: \(error.localizedDescription)")
        }
    }
    
    private func loadStickerAsset(_ sticker: Sticker, profile: AppProfile) -> Data? {
        let pipeline = ConversionPipeline(cache: AssetCache(baseDirectory: StickerStore().getCacheDirectory()))
        
        // For MVP, always use static PNG paste asset
        return pipeline.loadPasteAsset(for: sticker.id)
    }
    
    private func insertViaClipboard(_ imageData: Data, profile: AppProfile) async -> Bool {
        return await withCheckedContinuation { continuation in
            DispatchQueue.main.async {
                // Clear pasteboard
                self.pasteboard.clearContents()
                
                // Set image data
                guard let image = NSImage(data: imageData) else {
                    self.logger.error("Failed to create NSImage from data")
                    continuation.resume(returning: false)
                    return
                }
                
                self.pasteboard.setData(imageData, forType: .png)
                self.pasteboard.setData(image.tiffRepresentation, forType: .tiff)
                
                // Wait for paste delay
                DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(profile.pasteDelayMs)) {
                    let success = self.sendPasteKeystrokes()
                    continuation.resume(returning: success)
                }
            }
        }
    }
    
    private func sendPasteKeystrokes() -> Bool {
        guard AccessibilityChecker().isGranted else {
            logger.error("Accessibility permission not granted")
            return false
        }
        
        // Create Cmd+V keypress event
        guard let cmdVDown = CGEvent(keyboardEventSource: nil, virtualKey: 0x09, keyDown: true),
              let cmdVUp = CGEvent(keyboardEventSource: nil, virtualKey: 0x09, keyDown: false) else {
            logger.error("Failed to create keyboard events")
            return false
        }
        
        // Set command modifier
        cmdVDown.flags = .maskCommand
        cmdVUp.flags = .maskCommand
        
        // Send the events
        cmdVDown.post(tap: .cghidEventTap)
        cmdVUp.post(tap: .cghidEventTap)
        
        logger.debug("Sent Cmd+V keystrokes")
        return true
    }
    
    private func showDragProxy(_ imageData: Data, sticker: Sticker) async {
        await MainActor.run {
            DragProxyWindow.shared.show(with: imageData, sticker: sticker)
        }
    }
    
    private func showInsertionError(_ message: String) async {
        await MainActor.run {
            let alert = NSAlert()
            alert.messageText = "Insertion Failed"
            alert.informativeText = message
            alert.alertStyle = .warning
            alert.addButton(withTitle: "OK")
            alert.runModal()
        }
    }
    
    private func getActiveApplication() -> NSRunningApplication? {
        return NSWorkspace.shared.frontmostApplication
    }
    
    private func getProfileForApp(_ bundleId: String?) -> AppProfile {
        guard let bundleId = bundleId else {
            return AppDefaults.defaultProfile
        }
        
        // Check for saved custom profile
        // For MVP, use default profiles from AppProfiles
        if let profile = AppProfiles.commonProfiles.first(where: { $0.bundleId == bundleId }) {
            return profile
        }
        
        return AppDefaults.defaultProfile
    }
}