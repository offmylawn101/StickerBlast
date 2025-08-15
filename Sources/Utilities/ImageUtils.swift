import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

enum ImageUtils {
    
    static func calculateAspectFitSize(original: CGSize, target: CGSize) -> CGSize {
        let aspectRatio = original.width / original.height
        
        if original.width <= target.width && original.height <= target.height {
            return original
        }
        
        if original.width > original.height {
            let newWidth = target.width
            let newHeight = newWidth / aspectRatio
            return CGSize(width: newWidth, height: min(newHeight, target.height))
        } else {
            let newHeight = target.height
            let newWidth = newHeight * aspectRatio
            return CGSize(width: min(newWidth, target.width), height: newHeight)
        }
    }
    
    static func hasTransparentBackground(_ image: CGImage) -> Bool {
        let alphaInfo = image.alphaInfo
        return alphaInfo == .first || alphaInfo == .last || alphaInfo == .premultipliedFirst || alphaInfo == .premultipliedLast
    }
    
    static func generateThumbnail(from imageData: Data, size: CGSize) -> NSImage? {
        guard let source = CGImageSourceCreateWithData(imageData as CFData, nil),
              let cgImage = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
            return nil
        }
        
        let targetSize = calculateAspectFitSize(
            original: CGSize(width: cgImage.width, height: cgImage.height),
            target: size
        )
        
        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(
                data: nil,
                width: Int(targetSize.width),
                height: Int(targetSize.height),
                bitsPerComponent: 8,
                bytesPerRow: Int(targetSize.width) * 4,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
              ) else {
            return nil
        }
        
        context.interpolationQuality = .high
        context.draw(cgImage, in: CGRect(origin: .zero, size: targetSize))
        
        guard let thumbnailCGImage = context.makeImage() else {
            return nil
        }
        
        return NSImage(cgImage: thumbnailCGImage, size: targetSize)
    }
    
    static func optimizePNGForPaste(_ imageData: Data) -> Data? {
        guard let source = CGImageSourceCreateWithData(imageData as CFData, nil),
              let cgImage = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
            return nil
        }
        
        let mutableData = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(
            mutableData,
            UTType.png.identifier as CFString,
            1,
            nil
        ) else {
            return nil
        }
        
        let properties: [CFString: Any] = [
            kCGImageDestinationLossyCompressionQuality: 0.9,
            kCGImagePropertyPNGCompressionLevel: 6
        ]
        
        CGImageDestinationAddImage(destination, cgImage, properties as CFDictionary)
        
        guard CGImageDestinationFinalize(destination) else {
            return nil
        }
        
        return mutableData as Data
    }
    
    static func detectImageFormat(_ data: Data) -> String? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let type = CGImageSourceGetType(source) else {
            return nil
        }
        
        return type as String
    }
    
    static func getImageDimensions(_ data: Data) -> CGSize? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = properties[kCGImagePropertyPixelWidth] as? NSNumber,
              let height = properties[kCGImagePropertyPixelHeight] as? NSNumber else {
            return nil
        }
        
        return CGSize(width: width.doubleValue, height: height.doubleValue)
    }
}