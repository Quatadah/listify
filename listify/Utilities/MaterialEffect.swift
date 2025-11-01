//
//  MaterialEffect.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

/// Unified material effects for all iOS versions
struct MaterialEffect {
    /// Get the appropriate material background for the current iOS version
    static func background(style: MaterialStyle = .regular) -> some View {
        if VersionCompat.Features.liquidGlass {
            return AnyView(iOS26LiquidGlassBackground(style: style))
        } else {
            return AnyView(iOS18GlassmorphismBackground(style: style))
        }
    }
    
    enum MaterialStyle {
        case ultraThin
        case thin
        case regular
        case thick
        case ultraThick
        case bar
        case sidebar
    }
    
    @ViewBuilder
    private static func iOS26LiquidGlassBackground(style: MaterialStyle) -> some View {
        if #available(iOS 26.0, *) {
            ZStack {
                // Base liquid glass material
                switch style {
                case .ultraThin:
                    Rectangle().fill(.ultraThinMaterial)
                case .thin:
                    Rectangle().fill(.thinMaterial)
                case .regular:
                    Rectangle().fill(.regularMaterial)
                case .thick:
                    Rectangle().fill(.thickMaterial)
                case .ultraThick:
                    Rectangle().fill(.ultraThickMaterial)
                case .bar:
                    Rectangle().fill(.bar)
                case .sidebar:
                    // .sidebar is not a standard SwiftUI material, use .bar instead
                    Rectangle().fill(.bar)
                }
                
                // Liquid glass depth layers
                Rectangle()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [
                                .white.opacity(0.08),
                                .clear
                            ]),
                            center: .topLeading,
                            startRadius: 0,
                            endRadius: 200
                        )
                    )
            }
        } else {
            iOS18GlassmorphismBackground(style: style)
        }
    }
    
    @ViewBuilder
    private static func iOS18GlassmorphismBackground(style: MaterialStyle) -> some View {
        ZStack {
            // Base material
            switch style {
            case .ultraThin:
                Rectangle().fill(.ultraThinMaterial)
            case .thin:
                Rectangle().fill(.thinMaterial)
            case .regular:
                Rectangle().fill(.regularMaterial)
            case .thick:
                Rectangle().fill(.thickMaterial)
            case .ultraThick:
                Rectangle().fill(.ultraThickMaterial)
            case .bar:
                Rectangle().fill(.bar)
            case .sidebar:
                // .sidebar is not a standard SwiftUI material, use .bar instead
                Rectangle().fill(.bar)
            }
            
            // Glassmorphism overlay
            Rectangle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            .white.opacity(0.2),
                            .white.opacity(0.05),
                            .clear
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
    }
}

/// Card background with material effect
struct MaterialCard<Content: View>: View {
    let content: Content
    let cornerRadius: CGFloat
    let style: MaterialEffect.MaterialStyle
    
    init(
        cornerRadius: CGFloat = 16,
        style: MaterialEffect.MaterialStyle = .regular,
        @ViewBuilder content: () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.style = style
        self.content = content()
    }
    
    var body: some View {
        content
            .background(MaterialEffect.background(style: style))
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .shadow(
                color: .black.opacity(VersionCompat.Features.liquidGlass ? 0.15 : 0.1),
                radius: VersionCompat.Features.liquidGlass ? 20 : 10,
                x: 0,
                y: VersionCompat.Features.liquidGlass ? 8 : 4
            )
    }
}
