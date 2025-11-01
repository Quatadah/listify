//
//  IconPickerView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

struct IconPickerView: View {
    @Binding var selectedIcon: String
    @Binding var selectedColor: String?
    @Environment(\.dismiss) var dismiss
    
    let defaultIcons = [
        "list.bullet.clipboard", "cart.fill", "bag.fill", "basket.fill",
        "cart.circle.fill", "list.bullet", "checkmark.circle.fill", "star.fill",
        "heart.fill", "house.fill", "building.2.fill", "car.fill",
        "airplane", "gamecontroller.fill", "book.fill", "pencil",
        "scissors", "paintbrush.fill", "gift.fill", "birthday.cake.fill",
        "bell.fill", "calendar", "clock.fill", "location.fill",
        "figure.walk", "figure.run", "dumbbell.fill", "leaf.fill",
        "flame.fill", "drop.fill", "sun.max.fill", "moon.fill",
        "sparkles", "wand.and.stars", "star.circle.fill", "bolt.fill"
    ]
    
    let colors = [
        ("Blue", "#007AFF"),
        ("Green", "#34C759"),
        ("Orange", "#FF9500"),
        ("Red", "#FF3B30"),
        ("Purple", "#AF52DE"),
        ("Pink", "#FF2D55"),
        ("Teal", "#5AC8FA"),
        ("Indigo", "#5856D6"),
        ("Yellow", "#FFCC00"),
        ("Mint", "#00C7BE"),
        ("Brown", "#A2845E"),
        ("Gray", "#8E8E93")
    ]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Icon Selection
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Choose Icon")
                            .font(AppTheme.title3)
                            .foregroundColor(AppColors.primaryText)
                            .padding(.horizontal)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 6), spacing: 12) {
                            ForEach(defaultIcons, id: \.self) { iconName in
                                Button(action: {
                                    selectedIcon = iconName
                                    HapticFeedback.selection()
                                }) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(selectedIcon == iconName ? iconColor.opacity(0.2) : AppColors.groupedBackground)
                                            .frame(width: 50, height: 50)
                                        
                                        Image(systemName: iconName)
                                            .font(.title3)
                                            .foregroundColor(selectedIcon == iconName ? iconColor : AppColors.secondaryText)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Color Selection
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Choose Color")
                            .font(AppTheme.title3)
                            .foregroundColor(AppColors.primaryText)
                            .padding(.horizontal)
                        
                        HStack(spacing: 12) {
                            ForEach(colors, id: \.0) { colorName, hex in
                                Button(action: {
                                    if selectedColor == hex {
                                        selectedColor = nil
                                    } else {
                                        selectedColor = hex
                                    }
                                    HapticFeedback.selection()
                                }) {
                                    ZStack {
                                        Circle()
                                            .fill(Color(hex: hex))
                                            .frame(width: 44, height: 44)
                                        
                                        if selectedColor == hex {
                                            Image(systemName: "checkmark")
                                                .font(.caption)
                                                .fontWeight(.bold)
                                                .foregroundColor(.white)
                                        }
                                    }
                                    .overlay(
                                        Circle()
                                            .stroke(selectedColor == hex ? Color(hex: hex) : Color.clear, lineWidth: 3)
                                            .frame(width: 48, height: 48)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Choose Icon")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(AppColors.primaryAccent)
                }
            }
        }
    }
    
    private var iconColor: Color {
        if let colorHex = selectedColor, let color = Color(hex: colorHex) {
            return color
        }
        return AppColors.primaryAccent
    }
}

#Preview {
    IconPickerView(selectedIcon: .constant("cart.fill"), selectedColor: .constant("#007AFF"))
}

