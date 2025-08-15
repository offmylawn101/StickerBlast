import Foundation
import Logging

class ConversionPipeline {
    private let logger = Logger(label: "ConversionPipeline")
    private let decoder = WebPDecoder()
    private let exporter = PNGExporter()
    private let cache: AssetCache
    private let operationQueue: OperationQueue
    
    init(cache: AssetCache) {
        self.cache = cache
        self.operationQueue = OperationQueue()
        self.operationQueue.maxConcurrentOperationCount = 2
        self.operationQueue.qualityOfService = .userInitiated
    }
    
    func convertSticker(_ webpData: Data, sticker: Sticker) async throws -> ConversionResult {
        return try await withCheckedThrowingContinuation { continuation in
            operationQueue.addOperation {
                do {
                    let result = try self.performConversion(webpData, sticker: sticker)
                    continuation.resume(returning: result)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    private func performConversion(_ webpData: Data, sticker: Sticker) throws -> ConversionResult {
        logger.info("Converting sticker \(sticker.id) (\(webpData.count) bytes)")
        
        // Decode WebP to RGBA
        let decoded = try decoder.decode(webpData)
        
        // Generate preview (256px max)
        let previewData = try exporter.exportToPNG(decoded, maxSize: AppDefaults.previewSizePixels)
        let previewSaved = cache.saveAsset(previewData, stickerId: sticker.id, variant: .preview256)
        
        // Generate paste version (512px max)
        let pasteData = try exporter.exportToPNG(decoded, maxSize: AppDefaults.pasteSizePixels)
        let pasteSaved = cache.saveAsset(pasteData, stickerId: sticker.id, variant: .paste512)
        
        guard previewSaved && pasteSaved else {
            throw ConversionError.cacheSaveFailed
        }
        
        let previewAsset = Asset(
            stickerId: sticker.id,
            variant: .preview256,
            path: cache.getAssetPath(stickerId: sticker.id, variant: .preview256).path,
            sizeBytes: Int64(previewData.count),
            width: calculateScaledSize(original: decoded.width, maxSize: AppDefaults.previewSizePixels, aspectHeight: decoded.height).width,
            height: calculateScaledSize(original: decoded.width, maxSize: AppDefaults.previewSizePixels, aspectHeight: decoded.height).height
        )
        
        let pasteAsset = Asset(
            stickerId: sticker.id,
            variant: .paste512,
            path: cache.getAssetPath(stickerId: sticker.id, variant: .paste512).path,
            sizeBytes: Int64(pasteData.count),
            width: calculateScaledSize(original: decoded.width, maxSize: AppDefaults.pasteSizePixels, aspectHeight: decoded.height).width,
            height: calculateScaledSize(original: decoded.width, maxSize: AppDefaults.pasteSizePixels, aspectHeight: decoded.height).height
        )
        
        logger.info("Converted sticker \(sticker.id): preview=\(previewData.count)B, paste=\(pasteData.count)B")
        
        return ConversionResult(
            previewAsset: previewAsset,
            pasteAsset: pasteAsset
        )
    }
    
    private func calculateScaledSize(original: Int, maxSize: Int, aspectHeight: Int) -> (width: Int, height: Int) {
        if original <= maxSize && aspectHeight <= maxSize {
            return (original, aspectHeight)
        }
        
        let aspectRatio = Double(original) / Double(aspectHeight)
        
        if original > aspectHeight {
            let newWidth = maxSize
            let newHeight = Int(Double(newWidth) / aspectRatio)
            return (newWidth, newHeight)
        } else {
            let newHeight = maxSize
            let newWidth = Int(Double(newHeight) * aspectRatio)
            return (newWidth, newHeight)
        }
    }
    
    func hasProcessedAssets(for stickerId: String) -> Bool {
        return cache.hasAsset(stickerId: stickerId, variant: .preview256) &&
               cache.hasAsset(stickerId: stickerId, variant: .paste512)
    }
    
    func loadPreviewAsset(for stickerId: String) -> Data? {
        return cache.loadAsset(stickerId: stickerId, variant: .preview256)
    }
    
    func loadPasteAsset(for stickerId: String) -> Data? {
        return cache.loadAsset(stickerId: stickerId, variant: .paste512)
    }
}

struct ConversionResult {
    let previewAsset: Asset
    let pasteAsset: Asset
}

enum ConversionError: Error {
    case cacheSaveFailed
    case invalidInput
    case conversionFailed
}