//
//  MaterialView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

/// Material effect wrapper that uses iOS 26 liquid glass with iOS 18 fallback
struct MaterialView<Content: View>: View {
    let content: Content
    let material: MaterialEffect.MaterialStyle
    
    init(_ material: MaterialEffect.MaterialStyle = .regular, @ViewBuilder content: () -> Content) {
        self.material = material
        self.content = content()
    }
    
    var body: some View {
        if VersionCompat.Features.liquidGlass {
            // iOS 26: Use native liquid glass materials
            iOS26LiquidGlass
        } else {
            // iOS 18: Use glassmorphism fallback
            iOS18Glassmorphism
        }
    }
    
    @ViewBuilder
    private var iOS26LiquidGlass: some View {
        if #available(iOS 26.0, *) {
            content
                .background(.ultraThinMaterial)
                .background(blurBackground)
        } else {
            iOS18Glassmorphism
        }
    }
    
    @ViewBuilder
    private var iOS18Glassmorphism: some View {
        content
            .background(glassmorphismBackground)
    }
    
    @ViewBuilder
    private var blurBackground: some View {
        if #available(iOS 26.0, *) {
            // iOS 26 liquid glass effect layers
            ZStack {
                // Multiple blur layers for liquid glass effect
                Rectangle()
                    .fill(.ultraThinMaterial)
                
                // Additional depth layer
                Rectangle()
                    .fill(.white.opacity(0.05))
            }
        }
    }
    
    @ViewBuilder
    private var glassmorphismBackground: some View {
        ZStack {
            // Base blur
            Rectangle()
                .fill(.ultraThinMaterial)
            
            // Glassmorphism overlay
            Rectangle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            .white.opacity(0.15),
                            .white.opacity(0.05)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
    }
}

/// Convenience view modifier for applying material effects
struct MaterialEffectModifier: ViewModifier {
    let style: MaterialEffect.MaterialStyle
    
    func body(content: Content) -> some View {
        MaterialView(style) {
            content
        }
    }
}

extension View {
    /// Apply material effect with liquid glass (iOS 26) or glassmorphism (iOS 18)
    func materialEffect(_ style: MaterialEffect.MaterialStyle = .regular) -> some View {
        modifier(MaterialEffectModifier(style: style))
    }
}
