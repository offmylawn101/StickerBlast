import Foundation

struct Pack: Codable, Identifiable {
    let id: String
    let title: String
    let shortName: String
    let covers: [String] // sticker IDs
    let count: Int
    let lastSyncedAt: Date
    let isAnimated: Bool
    let isVideo: Bool
    
    init(id: String, title: String, shortName: String, covers: [String] = [], count: Int = 0, lastSyncedAt: Date = Date(), isAnimated: Bool = false, isVideo: Bool = false) {
        self.id = id
        self.title = title
        self.shortName = shortName
        self.covers = covers
        self.count = count
        self.lastSyncedAt = lastSyncedAt
        self.isAnimated = isAnimated
        self.isVideo = isVideo
    }
}

struct Sticker: Codable, Identifiable {
    let id: String
    let packId: String
    let emoji: String
    let tags: [String]
    let type: StickerType
    let bytesSHA256: String
    let width: Int
    let height: Int
    let animationMeta: AnimationMeta?
    
    enum StickerType: String, Codable {
        case staticSticker = "static"
        case tgs = "tgs"
        case webm = "webm"
    }
    
    init(id: String, packId: String, emoji: String, tags: [String] = [], type: StickerType, bytesSHA256: String, width: Int, height: Int, animationMeta: AnimationMeta? = nil) {
        self.id = id
        self.packId = packId
        self.emoji = emoji
        self.tags = tags
        self.type = type
        self.bytesSHA256 = bytesSHA256
        self.width = width
        self.height = height
        self.animationMeta = animationMeta
    }
}

struct AnimationMeta: Codable {
    let duration: Double?
    let fps: Int?
    let hasTransparency: Bool
    
    init(duration: Double? = nil, fps: Int? = nil, hasTransparency: Bool = true) {
        self.duration = duration
        self.fps = fps
        self.hasTransparency = hasTransparency
    }
}

struct Asset: Codable, Identifiable {
    let id: String
    let stickerId: String
    let variant: AssetVariant
    let path: String
    let sizeBytes: Int64
    let width: Int
    let height: Int
    let createdAt: Date
    
    enum AssetVariant: String, Codable {
        case preview256 = "preview256"
        case paste512 = "paste512"
        case gifLow = "gif_low"
        case apngLow = "apng_low"
    }
    
    init(stickerId: String, variant: AssetVariant, path: String, sizeBytes: Int64, width: Int, height: Int) {
        self.id = "\(stickerId)_\(variant.rawValue)"
        self.stickerId = stickerId
        self.variant = variant
        self.path = path
        self.sizeBytes = sizeBytes
        self.width = width
        self.height = height
        self.createdAt = Date()
    }
}

struct Favorite: Codable, Identifiable {
    let id: String
    let stickerId: String
    let order: Int
    let createdAt: Date
    
    init(stickerId: String, order: Int = 0) {
        self.id = stickerId
        self.stickerId = stickerId
        self.order = order
        self.createdAt = Date()
    }
}

struct Recent: Codable, Identifiable {
    let id: String
    let stickerId: String
    let usedAt: Date
    let appBundleId: String?
    
    init(stickerId: String, appBundleId: String? = nil) {
        self.id = "\(stickerId)_\(Int(Date().timeIntervalSince1970))"
        self.stickerId = stickerId
        self.usedAt = Date()
        self.appBundleId = appBundleId
    }
}

struct AppProfile: Codable, Identifiable {
    let id: String
    let bundleId: String
    let pasteMethod: PasteMethod
    let pasteDelayMs: Int
    let animatedPolicy: AnimatedPolicy
    
    enum PasteMethod: String, Codable {
        case clipboard = "clipboard"
        case drag = "drag"
    }
    
    enum AnimatedPolicy: String, Codable {
        case preferGif = "preferGif"
        case preferApng = "preferApng"
        case staticFallback = "staticFallback"
    }
    
    init(bundleId: String, pasteMethod: PasteMethod = .clipboard, pasteDelayMs: Int = 100, animatedPolicy: AnimatedPolicy = .staticFallback) {
        self.id = bundleId
        self.bundleId = bundleId
        self.pasteMethod = pasteMethod
        self.pasteDelayMs = pasteDelayMs
        self.animatedPolicy = animatedPolicy
    }
}