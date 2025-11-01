//
//  FloatingActionButton.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

struct FloatingActionButton: View {
    let icon: String
    let action: () -> Void
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            HapticFeedback.medium()
            action()
        }) {
            Image(systemName: icon)
                .font(.title2.weight(.semibold))
                .foregroundColor(.white)
                .frame(width: 56, height: 56)
                .background(
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        AppColors.primaryAccent,
                                        AppColors.primaryAccent.opacity(0.8)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        if VersionCompat.Features.liquidGlass {
                            Circle()
                                .fill(.ultraThinMaterial)
                                .opacity(0.3)
                        }
                    }
                )
                .clipShape(Circle())
                .shadow(
                    color: AppColors.primaryAccent.opacity(0.4),
                    radius: VersionCompat.Features.liquidGlass ? 16 : 12,
                    x: 0,
                    y: VersionCompat.Features.liquidGlass ? 8 : 6
                )
                .scaleEffect(isPressed ? 0.95 : 1.0)
                .animation(AppTheme.quickSpring, value: isPressed)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}

#Preview {
    FloatingActionButton(icon: "plus", action: {})
}

