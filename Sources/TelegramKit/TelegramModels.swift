import Foundation

struct TelegramStickerSet: Codable, Identifiable {
    let id: String
    let title: String
    let name: String
    let isInstalled: Bool
    let isArchived: Bool
    let isOfficial: Bool
    let isAnimated: Bool
    let isVideo: Bool
    let stickers: [TelegramSticker]
    let thumbnail: TelegramPhotoSize?
    
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case name
        case isInstalled = "is_installed"
        case isArchived = "is_archived"
        case isOfficial = "is_official"
        case isAnimated = "is_animated"
        case isVideo = "is_video"
        case stickers
        case thumbnail
    }
}

struct TelegramSticker: Codable, Identifiable {
    let id: String
    let setName: String
    let width: Int
    let height: Int
    let emoji: String
    let type: StickerType
    let thumbnail: TelegramPhotoSize?
    let sticker: TelegramFile
    
    enum StickerType: String, Codable {
        case regular
        case animated
        case video
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case setName = "set_name"
        case width
        case height
        case emoji
        case type
        case thumbnail
        case sticker
    }
}

struct TelegramFile: Codable {
    let id: Int32
    let size: Int64
    let expectedSize: Int64
    let local: TelegramLocalFile
    let remote: TelegramRemoteFile
    
    enum CodingKeys: String, CodingKey {
        case id
        case size
        case expectedSize = "expected_size"
        case local
        case remote
    }
}

struct TelegramLocalFile: Codable {
    let path: String
    let canBeDownloaded: Bool
    let canBeDeleted: Bool
    let isDownloadingActive: Bool
    let isDownloadingCompleted: Bool
    let downloadOffset: Int64
    let downloadedPrefixSize: Int64
    let downloadedSize: Int64
    
    enum CodingKeys: String, CodingKey {
        case path
        case canBeDownloaded = "can_be_downloaded"
        case canBeDeleted = "can_be_deleted"
        case isDownloadingActive = "is_downloading_active"
        case isDownloadingCompleted = "is_downloading_completed"
        case downloadOffset = "download_offset"
        case downloadedPrefixSize = "downloaded_prefix_size"
        case downloadedSize = "downloaded_size"
    }
}

struct TelegramRemoteFile: Codable {
    let id: String
    let uniqueId: String
    let isUploadingActive: Bool
    let isUploadingCompleted: Bool
    let uploadedSize: Int64
    
    enum CodingKeys: String, CodingKey {
        case id
        case uniqueId = "unique_id"
        case isUploadingActive = "is_uploading_active"
        case isUploadingCompleted = "is_uploading_completed"
        case uploadedSize = "uploaded_size"
    }
}

struct TelegramPhotoSize: Codable {
    let type: String
    let photo: TelegramFile
    let width: Int
    let height: Int
    let progressiveSizes: [Int]
    
    enum CodingKeys: String, CodingKey {
        case type
        case photo
        case width
        case height
        case progressiveSizes = "progressive_sizes"
    }
}