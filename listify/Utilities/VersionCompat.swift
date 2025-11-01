//
//  VersionCompat.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import Foundation
import SwiftUI

/// Utility for iOS version detection and feature availability checks
struct VersionCompat {
    /// Check if iOS 26.0+ features are available
    static var isIOS26Available: Bool {
        if #available(iOS 26.0, *) {
            return true
        }
        return false
    }
    
    /// Check if iOS 18.0+ features are available
    static var isIOS18Available: Bool {
        if #available(iOS 18.0, *) {
            return true
        }
        return false
    }
    
    /// Current iOS version as a string
    static var currentVersion: String {
        return UIDevice.current.systemVersion
    }
    
    /// Check if a specific iOS version is available
    static func isVersionAvailable(_ version: Double) -> Bool {
        let currentVersion = Double(UIDevice.current.systemVersion) ?? 0
        return currentVersion >= version
    }
    
    /// Feature flags for version-specific capabilities
    struct Features {
        static var liquidGlass: Bool {
            isIOS26Available
        }
        
        static var enhancedAnimations: Bool {
            isIOS26Available
        }
        
        static var advancedHaptics: Bool {
            isIOS26Available
        }
        
        static var modernContextMenus: Bool {
            isIOS26Available
        }
    }
}
