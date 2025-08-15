import SwiftUI
import Logging

struct PickerView: View {
    @StateObject private var store = StickerStore()
    @State private var selectedTab: Tab = .packs
    @State private var searchText = ""
    @State private var selectedSticker: Sticker?
    @FocusState private var isSearchFieldFocused: Bool
    
    private let logger = Logger(label: "PickerView")
    let onStickerSelected: (Sticker) -> Void
    
    enum Tab: String, CaseIterable {
        case favorites = "Favorites"
        case recents = "Recents" 
        case packs = "Packs"
        
        var icon: String {
            switch self {
            case .favorites: return "heart.fill"
            case .recents: return "clock.fill"
            case .packs: return "square.grid.2x2.fill"
            }
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Search bar
            SearchBar(text: $searchText, isSearchFieldFocused: $isSearchFieldFocused)
                .padding(.horizontal, 12)
                .padding(.top, 8)
            
            // Tabs
            TabsView(selectedTab: $selectedTab)
                .padding(.horizontal, 12)
                .padding(.top, 8)
            
            // Content area
            ScrollView {
                LazyVGrid(columns: gridColumns, spacing: AppDefaults.gridSpacing) {
                    ForEach(filteredStickers) { sticker in
                        GridItemView(sticker: sticker) {
                            handleStickerTap(sticker)
                        }
                        .onHover { hovering in
                            if hovering {
                                selectedSticker = sticker
                            }
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
            }
            .padding(.top, 8)
        }
        .frame(
            width: AppDefaults.pickerWindowWidth,
            height: AppDefaults.pickerWindowHeight
        )
        .background(Color(NSColor.controlBackgroundColor))
        .onAppear {
            loadStickers()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.willTerminateNotification)) { _ in
            // Save any pending state
        }
    }
    
    private var gridColumns: [GridItem] {
        let itemSize = AppDefaults.gridItemSize + AppDefaults.gridSpacing
        let columnsCount = max(1, Int(AppDefaults.pickerWindowWidth / itemSize))
        return Array(repeating: GridItem(.flexible(), spacing: AppDefaults.gridSpacing), count: columnsCount)
    }
    
    private var filteredStickers: [Sticker] {
        // TODO: Implement actual filtering logic
        // For now, return empty array as placeholder
        return []
    }
    
    private func loadStickers() {
        // TODO: Load stickers from store based on selected tab
        logger.info("Loading stickers for tab: \(selectedTab.rawValue)")
    }
    
    private func handleStickerTap(_ sticker: Sticker) {
        logger.info("Sticker tapped: \(sticker.id)")
        
        // Add to recents
        store.addToRecents(sticker.id)
        
        // Notify parent
        onStickerSelected(sticker)
    }
    
    func focusSearchField() {
        isSearchFieldFocused = true
    }
}

#if DEBUG
struct PickerView_Previews: PreviewProvider {
    static var previews: some View {
        PickerView { sticker in
            print("Selected: \(sticker.id)")
        }
        .frame(width: 480, height: 320)
    }
}
#endif