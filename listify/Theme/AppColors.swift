//
//  AppColors.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

struct AppColors {
    // Force initialization of ThemeManager to avoid linker issues
    private static let _initializeThemeManager: Void = {
        _ = ThemeManager.shared
    }()
    
    // Primary Accent Color
    static var primaryAccent: Color {
        _ = _initializeThemeManager
        return ThemeManager.shared.getColors().primaryAccent
    }
    
    // Secondary Accent
    static var secondaryAccent: Color {
        _ = _initializeThemeManager
        return ThemeManager.shared.getColors().secondaryAccent
    }
    
    // Background Colors
    static var background: Color {
        _ = _initializeThemeManager
        return ThemeManager.shared.getColors().background
    }
    
    static var groupedBackground: Color {
        _ = _initializeThemeManager
        return ThemeManager.shared.getColors().groupedBackground
    }
    
    // Text Colors
    static var primaryText: Color {
        _ = _initializeThemeManager
        return ThemeManager.shared.getColors().primaryText
    }
    
    static var secondaryText: Color {
        _ = _initializeThemeManager
        return ThemeManager.shared.getColors().secondaryText
    }
    
    static var tertiaryText: Color {
        _ = _initializeThemeManager
        return ThemeManager.shared.getColors().tertiaryText
    }
    
    static var placeholderText: Color {
        _ = _initializeThemeManager
        return ThemeManager.shared.getColors().placeholderText
    }
    
    // Error/Warning
    static var error: Color {
        _ = _initializeThemeManager
        return ThemeManager.shared.getColors().error
    }
    
    static var success: Color {
        _ = _initializeThemeManager
        return ThemeManager.shared.getColors().success
    }
    
    // Additional theme colors
    static var cardBackground: Color {
        _ = _initializeThemeManager
        return ThemeManager.shared.getColors().cardBackground
    }
    
    static var separator: Color {
        _ = _initializeThemeManager
        return ThemeManager.shared.getColors().separator
    }
}

// Helper extension to convert hex string to Color
extension Color {
    init?(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            return nil
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

