//
//  AppTheme.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

struct AppTheme {
    // Typography
    static let largeTitle = Font.largeTitle.weight(.bold)
    static let title1 = Font.title.weight(.bold)
    static let title2 = Font.title2.weight(.bold)
    static let title3 = Font.title3.weight(.semibold)
    static let body = Font.body
    static let subheadline = Font.subheadline
    static let footnote = Font.footnote
    static let caption = Font.caption
    
    // Spacing
    static let standardPadding: CGFloat = 16
    static let cardPadding: CGFloat = 16
    static let sectionSpacing: CGFloat = 8
    
    // Animations
    static var defaultSpring: Animation {
        if VersionCompat.Features.enhancedAnimations {
            return .spring(response: 0.5, dampingFraction: 0.7, blendDuration: 0)
        } else {
            return .spring(response: 0.6, dampingFraction: 0.8, blendDuration: 0)
        }
    }
    
    static var quickSpring: Animation {
        if VersionCompat.Features.enhancedAnimations {
            return .spring(response: 0.3, dampingFraction: 0.6, blendDuration: 0)
        } else {
            return .spring(response: 0.4, dampingFraction: 0.7, blendDuration: 0)
        }
    }
    
    static var smoothSpring: Animation {
        if VersionCompat.Features.enhancedAnimations {
            return .spring(response: 0.7, dampingFraction: 0.75, blendDuration: 0)
        } else {
            return .spring(response: 0.8, dampingFraction: 0.8, blendDuration: 0)
        }
    }
    
    // Button Styles - These are used via .buttonStyle() modifier directly
    
    // Card Style
    static func cardStyle() -> some ViewModifier {
        CardModifier()
    }
}

// Custom Button Styles
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(AppColors.primaryAccent)
            .cornerRadius(10)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .foregroundColor(AppColors.primaryAccent)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(AppColors.primaryAccent, lineWidth: 1.5)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
    }
}

struct TextButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body)
            .foregroundColor(AppColors.primaryAccent)
            .opacity(configuration.isPressed ? 0.6 : 1.0)
    }
}

// Card Modifier
struct CardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(AppTheme.cardPadding)
            .background(AppColors.cardBackground)
            .cornerRadius(12)
    }
}

extension View {
    func appCardStyle() -> some View {
        modifier(CardModifier())
    }
}

