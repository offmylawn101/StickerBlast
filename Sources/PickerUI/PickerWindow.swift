import AppKit
import SwiftUI
import Logging

class PickerWindow: NSPanel {
    static let shared = PickerWindow()
    
    private let logger = Logger(label: "PickerWindow")
    private var hostingView: NSHostingView<PickerView>?
    
    private init() {
        super.init(
            contentRect: NSRect(
                x: 0, y: 0,
                width: AppDefaults.pickerWindowWidth,
                height: AppDefaults.pickerWindowHeight
            ),
            styleMask: [.nonactivatingPanel, .titled, .closable],
            backing: .buffered,
            defer: false
        )
        
        setupWindow()
        setupContent()
    }
    
    private func setupWindow() {
        level = .modalPanel
        isFloatingPanel = true
        hidesOnDeactivate = true
        isMovableByWindowBackground = true
        backgroundColor = NSColor.controlBackgroundColor
        title = "StickerBlast"
        
        // Make it appear in center of screen initially
        center()
    }
    
    private func setupContent() {
        let pickerView = PickerView { [weak self] sticker in
            self?.handleStickerSelected(sticker)
        }
        
        hostingView = NSHostingView(rootView: pickerView)
        contentView = hostingView
    }
    
    func show() {
        logger.info("Showing picker window")
        
        // Position near mouse cursor or center of active screen
        positionNearCursor()
        
        makeKeyAndOrderFront(nil)
        
        // Focus the search field if available
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.hostingView?.rootView.focusSearchField()
        }
    }
    
    func hide() {
        logger.info("Hiding picker window")
        orderOut(nil)
    }
    
    private func positionNearCursor() {
        let mouseLocation = NSEvent.mouseLocation
        let screenFrame = NSScreen.main?.frame ?? NSRect.zero
        
        var windowFrame = frame
        windowFrame.origin.x = mouseLocation.x - windowFrame.width / 2
        windowFrame.origin.y = mouseLocation.y - windowFrame.height / 2
        
        // Keep window on screen
        if windowFrame.minX < screenFrame.minX {
            windowFrame.origin.x = screenFrame.minX + 20
        }
        if windowFrame.maxX > screenFrame.maxX {
            windowFrame.origin.x = screenFrame.maxX - windowFrame.width - 20
        }
        if windowFrame.minY < screenFrame.minY {
            windowFrame.origin.y = screenFrame.minY + 20
        }
        if windowFrame.maxY > screenFrame.maxY {
            windowFrame.origin.y = screenFrame.maxY - windowFrame.height - 20
        }
        
        setFrame(windowFrame, display: false)
    }
    
    private func handleStickerSelected(_ sticker: Sticker) {
        logger.info("Sticker selected: \(sticker.id)")
        
        // Hide window first
        hide()
        
        // Handle insertion
        Task {
            await PasteboardInserter.shared.insertSticker(sticker)
        }
    }
    
    override func keyDown(with event: NSEvent) {
        // Handle escape key to close
        if event.keyCode == 53 { // Escape key
            hide()
            return
        }
        
        super.keyDown(with: event)
    }
}