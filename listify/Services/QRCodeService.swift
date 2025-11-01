//
//  QRCodeService.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import Foundation
import SwiftUI
import CoreImage
import CoreImage.CIFilterBuiltins

#if canImport(UIKit)
import UIKit
#endif

class QRCodeService {
    static let shared = QRCodeService()
    
    private init() {}
    
    func generateQRCode(from string: String) -> UIImage? {
        let context = CIContext()
        let filter = CIFilter.qrCodeGenerator()
        
        filter.message = Data(string.utf8)
        filter.correctionLevel = "M"
        
        guard let outputImage = filter.outputImage else {
            return nil
        }
        
        let transform = CGAffineTransform(scaleX: 10, y: 10)
        let scaledImage = outputImage.transformed(by: transform)
        
        guard let cgImage = context.createCGImage(scaledImage, from: scaledImage.extent) else {
            return nil
        }
        
        return UIImage(cgImage: cgImage)
    }
    
    func generateQRCode(for shareCode: String) -> UIImage? {
        let shareableLink = "\(Constants.shareableLinkBase)\(shareCode)"
        return generateQRCode(from: shareableLink)
    }
    
    func parseShareCode(from qrString: String) -> String? {
        guard qrString.hasPrefix(Constants.shareableLinkBase) else {
            return nil
        }
        return String(qrString.dropFirst(Constants.shareableLinkBase.count))
    }
}

