import Foundation
import Logging

class AssetCache {
    private let logger = Logger(label: "AssetCache")
    private let baseDirectory: URL
    private let fileManager = FileManager.default
    
    init(baseDirectory: URL) {
        self.baseDirectory = baseDirectory
        createDirectoryStructure()
    }
    
    private func createDirectoryStructure() {
        let directories = [
            "previews",
            "paste",
            "gif", // V2
            "apng" // V2
        ]
        
        for dir in directories {
            let path = baseDirectory.appendingPathComponent(dir)
            try? fileManager.createDirectory(at: path, withIntermediateDirectories: true)
        }
    }
    
    func getAssetPath(stickerId: String, variant: Asset.AssetVariant) -> URL {
        let subdir = subdirectory(for: variant)
        let filename = "\(stickerId).\(fileExtension(for: variant))"
        return baseDirectory.appendingPathComponent(subdir).appendingPathComponent(filename)
    }
    
    func hasAsset(stickerId: String, variant: Asset.AssetVariant) -> Bool {
        let path = getAssetPath(stickerId: stickerId, variant: variant)
        return fileManager.fileExists(atPath: path.path)
    }
    
    func loadAsset(stickerId: String, variant: Asset.AssetVariant) -> Data? {
        let path = getAssetPath(stickerId: stickerId, variant: variant)
        
        guard fileManager.fileExists(atPath: path.path) else {
            return nil
        }
        
        do {
            return try Data(contentsOf: path)
        } catch {
            logger.error("Failed to load asset \(stickerId) variant \(variant): \(error)")
            return nil
        }
    }
    
    func saveAsset(_ data: Data, stickerId: String, variant: Asset.AssetVariant) -> Bool {
        let path = getAssetPath(stickerId: stickerId, variant: variant)
        
        do {
            try data.write(to: path)
            logger.debug("Saved asset \(stickerId) variant \(variant) (\(data.count) bytes)")
            return true
        } catch {
            logger.error("Failed to save asset \(stickerId) variant \(variant): \(error)")
            return false
        }
    }
    
    func removeAsset(stickerId: String, variant: Asset.AssetVariant) {
        let path = getAssetPath(stickerId: stickerId, variant: variant)
        try? fileManager.removeItem(at: path)
    }
    
    func getCacheSize() -> Int64 {
        var totalSize: Int64 = 0
        
        guard let enumerator = fileManager.enumerator(at: baseDirectory, includingPropertiesForKeys: [.fileSizeKey]) else {
            return 0
        }
        
        for case let fileURL as URL in enumerator {
            do {
                let resourceValues = try fileURL.resourceValues(forKeys: [.fileSizeKey])
                totalSize += Int64(resourceValues.fileSize ?? 0)
            } catch {
                continue
            }
        }
        
        return totalSize
    }
    
    func pruneOldAssets(olderThanDays: Int = 30) {
        let cutoffDate = Date().addingTimeInterval(-TimeInterval(olderThanDays * 24 * 60 * 60))
        
        guard let enumerator = fileManager.enumerator(at: baseDirectory, includingPropertiesForKeys: [.creationDateKey]) else {
            return
        }
        
        var removedCount = 0
        var removedBytes: Int64 = 0
        
        for case let fileURL as URL in enumerator {
            do {
                let resourceValues = try fileURL.resourceValues(forKeys: [.creationDateKey, .fileSizeKey])
                
                if let creationDate = resourceValues.creationDate,
                   creationDate < cutoffDate {
                    
                    let fileSize = Int64(resourceValues.fileSize ?? 0)
                    try fileManager.removeItem(at: fileURL)
                    
                    removedCount += 1
                    removedBytes += fileSize
                }
            } catch {
                logger.warning("Failed to check/remove file \(fileURL): \(error)")
            }
        }
        
        if removedCount > 0 {
            logger.info("Pruned \(removedCount) old assets (\(removedBytes) bytes)")
        }
    }
    
    private func subdirectory(for variant: Asset.AssetVariant) -> String {
        switch variant {
        case .preview256:
            return "previews"
        case .paste512:
            return "paste"
        case .gifLow:
            return "gif"
        case .apngLow:
            return "apng"
        }
    }
    
    private func fileExtension(for variant: Asset.AssetVariant) -> String {
        switch variant {
        case .preview256, .paste512:
            return "png"
        case .gifLow:
            return "gif"
        case .apngLow:
            return "png" // APNG is still PNG format
        }
    }
}