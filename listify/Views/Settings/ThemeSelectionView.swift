//
//  ThemeSelectionView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

struct ThemeSelectionView: View {
    @ObservedObject private var themeManager = ThemeManager.shared
    
    var body: some View {
        List {
            Section {
                ForEach(AppThemeOption.allCases, id: \.self) { theme in
                    Button(action: {
                        themeManager.currentTheme = theme
                    }) {
                        HStack {
                            Image(systemName: theme.icon)
                                .foregroundColor(themeColor(for: theme))
                                .frame(width: 30)
                            
                            Text(theme.displayName)
                                .foregroundColor(AppColors.primaryText)
                            
                            Spacer()
                            
                            if themeManager.currentTheme == theme {
                                Image(systemName: "checkmark")
                                    .foregroundColor(AppColors.primaryAccent)
                                    .font(.body.weight(.semibold))
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            } header: {
                Text("Appearance")
            } footer: {
                Text("Choose a theme that matches your style. Custom themes adapt to your system's light or dark mode preference.")
            }
            
            // Preview section
            Section {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Preview")
                        .font(AppTheme.title3)
                        .foregroundColor(AppColors.primaryText)
                    
                    // Preview card
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Shopping List")
                            .font(AppTheme.title3)
                            .foregroundColor(AppColors.primaryText)
                        
                        HStack {
                            Circle()
                                .fill(AppColors.primaryAccent)
                                .frame(width: 12, height: 12)
                            
                            Text("Milk")
                                .foregroundColor(AppColors.primaryText)
                            
                            Spacer()
                            
                            Text("1")
                                .foregroundColor(AppColors.secondaryText)
                                .font(AppTheme.footnote)
                        }
                        
                        HStack {
                            Circle()
                                .fill(AppColors.success)
                                .frame(width: 12, height: 12)
                            
                            Text("Bread")
                                .foregroundColor(AppColors.primaryText)
                            
                            Spacer()
                            
                            Image(systemName: "checkmark")
                                .foregroundColor(AppColors.success)
                                .font(.caption)
                        }
                        .opacity(0.7)
                    }
                    .padding()
                    .background(AppColors.cardBackground)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(AppColors.separator.opacity(0.3), lineWidth: 1)
                    )
                }
                .padding(.vertical, 8)
            }
        }
        .navigationTitle("Theme")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func themeColor(for theme: AppThemeOption) -> Color {
        switch theme {
        case .system:
            return .blue
        case .light:
            return .yellow
        case .dark:
            return .indigo
        case .blue:
            return Color(hex: "#0077BE") ?? .blue
        case .green:
            return Color(hex: "#2D8659") ?? .green
        case .purple:
            return Color(hex: "#7B2CBF") ?? .purple
        case .orange:
            return Color(hex: "#F77F00") ?? .orange
        }
    }
}

#Preview {
    NavigationStack {
        ThemeSelectionView()
    }
}

