//
//  Theme.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

enum AppThemeOption: String, Codable, CaseIterable {
    case system = "system"
    case light = "light"
    case dark = "dark"
    case blue = "blue"
    case green = "green"
    case purple = "purple"
    case orange = "orange"
    
    var displayName: String {
        switch self {
        case .system:
            return "System"
        case .light:
            return "Light"
        case .dark:
            return "Dark"
        case .blue:
            return "Ocean Blue"
        case .green:
            return "Forest Green"
        case .purple:
            return "Royal Purple"
        case .orange:
            return "Sunset Orange"
        }
    }
    
    var icon: String {
        switch self {
        case .system:
            return "circle.lefthalf.filled"
        case .light:
            return "sun.max.fill"
        case .dark:
            return "moon.fill"
        case .blue:
            return "drop.fill"
        case .green:
            return "leaf.fill"
        case .purple:
            return "sparkles"
        case .orange:
            return "flame.fill"
        }
    }
    
    var colorScheme: ColorScheme? {
        switch self {
        case .system:
            return nil
        case .light:
            return .light
        case .dark:
            return .dark
        case .blue, .green, .purple, .orange:
            return nil // Custom themes can work with both light and dark
        }
    }
}

// Theme color definitions
struct ThemeColors {
    let primaryAccent: Color
    let secondaryAccent: Color
    let background: Color
    let groupedBackground: Color
    let primaryText: Color
    let secondaryText: Color
    let tertiaryText: Color
    let placeholderText: Color
    let error: Color
    let success: Color
    let cardBackground: Color
    let separator: Color
    
    // Dark theme colors
    static let dark = ThemeColors(
        primaryAccent: Color(hex: "#0A84FF") ?? Color.blue,
        secondaryAccent: Color(hex: "#8E8E93") ?? Color.gray,
        background: Color(hex: "#000000") ?? Color.black,
        groupedBackground: Color(hex: "#1C1C1E") ?? Color.black.opacity(0.8),
        primaryText: Color(hex: "#FFFFFF") ?? Color.white,
        secondaryText: Color(hex: "#EBEBF5") ?? Color.white.opacity(0.6),
        tertiaryText: Color(hex: "#EBEBF5") ?? Color.white.opacity(0.4),
        placeholderText: Color(hex: "#8E8E93") ?? Color.gray,
        error: Color(hex: "#FF3B30") ?? Color.red,
        success: Color(hex: "#34C759") ?? Color.green,
        cardBackground: Color(hex: "#2C2C2E") ?? Color.gray.opacity(0.3),
        separator: Color(hex: "#38383A") ?? Color.gray.opacity(0.5)
    )
    
    // Light theme colors
    static let light = ThemeColors(
        primaryAccent: Color(hex: "#007AFF") ?? Color.blue,
        secondaryAccent: Color(hex: "#C7C7CC") ?? Color.gray,
        background: Color(hex: "#FFFFFF") ?? Color.white,
        groupedBackground: Color(hex: "#F2F2F7") ?? Color.gray.opacity(0.1),
        primaryText: Color(hex: "#000000") ?? Color.black,
        secondaryText: Color(hex: "#3C3C43") ?? Color.black.opacity(0.6),
        tertiaryText: Color(hex: "#3C3C43") ?? Color.black.opacity(0.4),
        placeholderText: Color(hex: "#8E8E93") ?? Color.gray,
        error: Color(hex: "#FF3B30") ?? Color.red,
        success: Color(hex: "#34C759") ?? Color.green,
        cardBackground: Color(hex: "#FFFFFF") ?? Color.white,
        separator: Color(hex: "#C6C6C8") ?? Color.gray.opacity(0.3)
    )
    
    // Ocean Blue theme
    static let blue = ThemeColors(
        primaryAccent: Color(hex: "#0077BE") ?? Color.blue,
        secondaryAccent: Color(hex: "#4A90E2") ?? Color.blue.opacity(0.6),
        background: Color(hex: "#E8F4F8") ?? Color.blue.opacity(0.05),
        groupedBackground: Color(hex: "#F0F8FF") ?? Color.blue.opacity(0.1),
        primaryText: Color(hex: "#003366") ?? Color.blue.opacity(0.9),
        secondaryText: Color(hex: "#005580") ?? Color.blue.opacity(0.7),
        tertiaryText: Color(hex: "#0066AA") ?? Color.blue.opacity(0.5),
        placeholderText: Color(hex: "#6699CC") ?? Color.blue.opacity(0.5),
        error: Color(hex: "#E74C3C") ?? Color.red,
        success: Color(hex: "#27AE60") ?? Color.green,
        cardBackground: Color(hex: "#FFFFFF") ?? Color.white,
        separator: Color(hex: "#B3D9FF") ?? Color.blue.opacity(0.3)
    )
    
    // Forest Green theme
    static let green = ThemeColors(
        primaryAccent: Color(hex: "#2D8659") ?? Color.green,
        secondaryAccent: Color(hex: "#52B788") ?? Color.green.opacity(0.7),
        background: Color(hex: "#F0F9F5") ?? Color.green.opacity(0.05),
        groupedBackground: Color(hex: "#F7FDF9") ?? Color.green.opacity(0.1),
        primaryText: Color(hex: "#1B4332") ?? Color.green.opacity(0.9),
        secondaryText: Color(hex: "#2D6A4F") ?? Color.green.opacity(0.7),
        tertiaryText: Color(hex: "#40916C") ?? Color.green.opacity(0.5),
        placeholderText: Color(hex: "#74C69D") ?? Color.green.opacity(0.5),
        error: Color(hex: "#E74C3C") ?? Color.red,
        success: Color(hex: "#2D8659") ?? Color.green,
        cardBackground: Color(hex: "#FFFFFF") ?? Color.white,
        separator: Color(hex: "#B7E4C7") ?? Color.green.opacity(0.3)
    )
    
    // Royal Purple theme
    static let purple = ThemeColors(
        primaryAccent: Color(hex: "#7B2CBF") ?? Color.purple,
        secondaryAccent: Color(hex: "#9D4EDD") ?? Color.purple.opacity(0.7),
        background: Color(hex: "#F8F4FF") ?? Color.purple.opacity(0.05),
        groupedBackground: Color(hex: "#FAF7FF") ?? Color.purple.opacity(0.1),
        primaryText: Color(hex: "#240046") ?? Color.purple.opacity(0.9),
        secondaryText: Color(hex: "#3C096C") ?? Color.purple.opacity(0.7),
        tertiaryText: Color(hex: "#5A189A") ?? Color.purple.opacity(0.5),
        placeholderText: Color(hex: "#C77DFF") ?? Color.purple.opacity(0.5),
        error: Color(hex: "#E74C3C") ?? Color.red,
        success: Color(hex: "#27AE60") ?? Color.green,
        cardBackground: Color(hex: "#FFFFFF") ?? Color.white,
        separator: Color(hex: "#E0AAFF") ?? Color.purple.opacity(0.3)
    )
    
    // Sunset Orange theme
    static let orange = ThemeColors(
        primaryAccent: Color(hex: "#F77F00") ?? Color.orange,
        secondaryAccent: Color(hex: "#FCBF49") ?? Color.orange.opacity(0.7),
        background: Color(hex: "#FFF8F0") ?? Color.orange.opacity(0.05),
        groupedBackground: Color(hex: "#FFFDF7") ?? Color.orange.opacity(0.1),
        primaryText: Color(hex: "#6B2E00") ?? Color.orange.opacity(0.9),
        secondaryText: Color(hex: "#B85500") ?? Color.orange.opacity(0.7),
        tertiaryText: Color(hex: "#E85D00") ?? Color.orange.opacity(0.5),
        placeholderText: Color(hex: "#FFB84D") ?? Color.orange.opacity(0.5),
        error: Color(hex: "#E74C3C") ?? Color.red,
        success: Color(hex: "#27AE60") ?? Color.green,
        cardBackground: Color(hex: "#FFFFFF") ?? Color.white,
        separator: Color(hex: "#FFD699") ?? Color.orange.opacity(0.3)
    )
    
    static func colors(for theme: AppThemeOption, isDarkMode: Bool) -> ThemeColors {
        switch theme {
        case .system, .light:
            return isDarkMode ? .dark : .light
        case .dark:
            return .dark
        case .blue:
            return .blue
        case .green:
            return .green
        case .purple:
            return .purple
        case .orange:
            return .orange
        }
    }
}

