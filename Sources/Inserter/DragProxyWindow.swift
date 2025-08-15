import AppKit
import SwiftUI
import Logging

class DragProxyWindow: NSPanel {
    static let shared = DragProxyWindow()
    
    private let logger = Logger(label: "DragProxyWindow")
    private var hostingView: NSHostingView<DragProxyView>?
    private var currentImageData: Data?
    private var currentSticker: Sticker?
    
    private init() {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 120, height: 120),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        
        setupWindow()
    }
    
    private func setupWindow() {
        level = .modalPanel
        isFloatingPanel = true
        hasShadow = true
        backgroundColor = .clear
        isOpaque = false
        ignoresMouseEvents = false
        
        // Start hidden
        orderOut(nil)
    }
    
    func show(with imageData: Data, sticker: Sticker) {
        logger.info("Showing drag proxy for sticker: \(sticker.id)")
        
        currentImageData = imageData
        currentSticker = sticker
        
        // Create the hosting view with the image
        let dragView = DragProxyView(
            imageData: imageData,
            sticker: sticker
        ) { [weak self] in
            self?.hide()
        }
        
        hostingView = NSHostingView(rootView: dragView)
        contentView = hostingView
        
        // Position near mouse cursor
        positionNearCursor()
        
        // Show window
        makeKeyAndOrderFront(nil)
        
        // Auto-hide after 10 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 10) {
            self.hide()
        }
    }
    
    func hide() {
        logger.info("Hiding drag proxy")
        orderOut(nil)
        currentImageData = nil
        currentSticker = nil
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
}

struct DragProxyView: View {
    let imageData: Data
    let sticker: Sticker
    let onClose: () -> Void
    
    @State private var image: NSImage?
    @State private var isDragging = false
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(.regularMaterial)
                    .shadow(radius: 8)
                
                Group {
                    if let image = image {
                        Image(nsImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(maxWidth: 80, maxHeight: 80)
                    } else {
                        Text(sticker.emoji)
                            .font(.system(size: 32))
                    }
                }
                .scaleEffect(isDragging ? 1.1 : 1.0)
                .animation(.easeInOut(duration: 0.2), value: isDragging)
            }
            .frame(width: 100, height: 100)
            .onDrag {
                isDragging = true
                return NSItemProvider(object: image ?? NSImage())
            }
            
            Text("Drag to paste")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Button("Close") {
                onClose()
            }
            .font(.caption)
        }
        .padding(10)
        .onAppear {
            if let nsImage = NSImage(data: imageData) {
                image = nsImage
            }
        }
    }
}

#if DEBUG
struct DragProxyView_Previews: PreviewProvider {
    static var previews: some View {
        DragProxyView(
            imageData: Data(),
            sticker: Sticker(
                id: "preview",
                packId: "pack1",
                emoji: "😀",
                type: .staticSticker,
                bytesSHA256: "abc123",
                width: 512,
                height: 512
            )
        ) {
            print("Close")
        }
        .frame(width: 120, height: 120)
    }
}
#endif