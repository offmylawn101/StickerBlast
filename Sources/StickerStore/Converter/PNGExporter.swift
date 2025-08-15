import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
import Logging

class PNGExporter {
    private let logger = Logger(label: "PNGExporter")
    
    func exportToPNG(_ image: DecodedImage, maxSize: Int = 512) throws -> Data {
        logger.debug("Exporting RGBA to PNG: \(image.width)x\(image.height) -> max \(maxSize)px")
        
        // Calculate target size maintaining aspect ratio
        let targetSize = calculateTargetSize(width: image.width, height: image.height, maxSize: maxSize)
        
        // Create color space
        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) else {
            throw PNGError.colorSpaceCreationFailed
        }
        
        // Create data provider from RGBA data
        guard let dataProvider = CGDataProvider(data: image.data as CFData) else {
            throw PNGError.dataProviderCreationFailed
        }
        
        // Create CGImage from RGBA data
        guard let cgImage = CGImage(
            width: image.width,
            height: image.height,
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            bytesPerRow: image.width * 4,
            space: colorSpace,
            bitmapInfo: [.byteOrder32Big, .premultipliedLast],
            provider: dataProvider,
            decode: nil,
            shouldInterpolate: true,
            intent: .defaultIntent
        ) else {
            throw PNGError.cgImageCreationFailed
        }
        
        // Scale if needed
        let finalImage: CGImage
        if targetSize.width != image.width || targetSize.height != image.height {
            finalImage = try scaleImage(cgImage, to: targetSize)
        } else {
            finalImage = cgImage
        }
        
        // Export to PNG
        let mutableData = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(mutableData, UTType.png.identifier as CFString, 1, nil) else {
            throw PNGError.destinationCreationFailed
        }
        
        // Configure PNG properties for optimization
        let properties: [CFString: Any] = [
            kCGImageDestinationLossyCompressionQuality: 1.0,
            kCGImagePropertyPNGCompressionLevel: 6 // Good balance between size and speed
        ]
        
        CGImageDestinationAddImage(destination, finalImage, properties as CFDictionary)
        
        guard CGImageDestinationFinalize(destination) else {
            throw PNGError.exportFailed
        }
        
        let resultData = mutableData as Data
        logger.debug("Exported PNG: \(targetSize.width)x\(targetSize.height) (\(resultData.count) bytes)")
        
        return resultData
    }
    
    private func calculateTargetSize(width: Int, height: Int, maxSize: Int) -> CGSize {
        let aspectRatio = Double(width) / Double(height)
        
        if width <= maxSize && height <= maxSize {
            return CGSize(width: width, height: height)
        }
        
        if width > height {
            let newWidth = maxSize
            let newHeight = Int(Double(newWidth) / aspectRatio)
            return CGSize(width: newWidth, height: newHeight)
        } else {
            let newHeight = maxSize
            let newWidth = Int(Double(newHeight) * aspectRatio)
            return CGSize(width: newWidth, height: newHeight)
        }
    }
    
    private func scaleImage(_ image: CGImage, to size: CGSize) throws -> CGImage {
        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) else {
            throw PNGError.colorSpaceCreationFailed
        }
        
        guard let context = CGContext(
            data: nil,
            width: Int(size.width),
            height: Int(size.height),
            bitsPerComponent: 8,
            bytesPerRow: Int(size.width) * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            throw PNGError.contextCreationFailed
        }
        
        // Use high quality scaling
        context.interpolationQuality = .high
        context.draw(image, in: CGRect(origin: .zero, size: size))
        
        guard let scaledImage = context.makeImage() else {
            throw PNGError.scalingFailed
        }
        
        return scaledImage
    }
}

enum PNGError: Error {
    case colorSpaceCreationFailed
    case dataProviderCreationFailed
    case cgImageCreationFailed
    case destinationCreationFailed
    case exportFailed
    case contextCreationFailed
    case scalingFailed
}