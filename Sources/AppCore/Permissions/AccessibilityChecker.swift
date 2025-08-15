import Foundation
import ApplicationServices
import Logging

class AccessibilityChecker: ObservableObject {
    @Published var isGranted: Bool = false
    
    private let logger = Logger(label: "AccessibilityChecker")
    
    init() {
        checkStatus()
    }
    
    func checkStatus() {
        isGranted = AXIsProcessTrusted()
        logger.info("Accessibility permission status: \(isGranted)")
    }
    
    func requestPermission() {
        logger.info("Requesting accessibility permission")
        
        let options = [kAXTrustedCheckOptionPrompt.takeRetainedValue(): true] as CFDictionary
        let trusted = AXIsProcessTrustedWithOptions(options)
        
        isGranted = trusted
        
        if !trusted {
            logger.warning("Accessibility permission denied")
            showPermissionDialog()
        }
    }
    
    private func showPermissionDialog() {
        DispatchQueue.main.async {
            let alert = NSAlert()
            alert.messageText = "Accessibility Permission Required"
            alert.informativeText = """
            StickerBlast needs accessibility permission to paste stickers into other apps.
            
            Please go to System Preferences → Security & Privacy → Privacy → Accessibility and enable StickerBlast.
            """
            alert.alertStyle = .informational
            alert.addButton(withTitle: "Open System Preferences")
            alert.addButton(withTitle: "Later")
            
            let response = alert.runModal()
            if response == .alertFirstButtonReturn {
                self.openAccessibilityPreferences()
            }
        }
    }
    
    private func openAccessibilityPreferences() {
        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
        NSWorkspace.shared.open(url)
    }
}

import AppKit