import SwiftUI
import Logging

struct GridItemView: View {
    let sticker: Sticker
    let onTap: () -> Void
    
    @State private var previewImage: NSImage?
    @State private var isLoading = true
    @State private var loadFailed = false
    
    private let logger = Logger(label: "GridItemView")
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(NSColor.controlColor))
                    .frame(
                        width: AppDefaults.gridItemSize,
                        height: AppDefaults.gridItemSize
                    )
                
                if isLoading {
                    ProgressView()
                        .scaleEffect(0.7)
                } else if loadFailed {
                    Image(systemName: "exclamationmark.triangle")
                        .foregroundColor(.secondary)
                } else if let image = previewImage {
                    Image(nsImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxWidth: AppDefaults.gridItemSize - 8, maxHeight: AppDefaults.gridItemSize - 8)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                } else {
                    Text(sticker.emoji)
                        .font(.title2)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.accentColor.opacity(0.3), lineWidth: 1)
                .opacity(0) // Hidden by default, shown on hover
        )
        .onHover { hovering in
            // Add subtle hover effect
        }
        .onAppear {
            loadPreviewImage()
        }
        .help(sticker.emoji) // Tooltip
    }
    
    private func loadPreviewImage() {
        Task {
            do {
                let pipeline = ConversionPipeline(cache: AssetCache(baseDirectory: StickerStore().getCacheDirectory()))
                
                if let imageData = pipeline.loadPreviewAsset(for: sticker.id),
                   let nsImage = NSImage(data: imageData) {
                    
                    await MainActor.run {
                        self.previewImage = nsImage
                        self.isLoading = false
                    }
                } else {
                    await MainActor.run {
                        self.loadFailed = true
                        self.isLoading = false
                    }
                }
            } catch {
                logger.error("Failed to load preview for sticker \(sticker.id): \(error)")
                await MainActor.run {
                    self.loadFailed = true
                    self.isLoading = false
                }
            }
        }
    }
}

#if DEBUG
struct GridItemView_Previews: PreviewProvider {
    static var previews: some View {
        GridItemView(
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
            print("Tapped")
        }
        .padding()
    }
}
#endif