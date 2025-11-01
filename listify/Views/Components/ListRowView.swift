//
//  ListRowView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

struct ListRowView: View {
    let list: ShoppingList
    var onShare: (() -> Void)?
    var onArchive: (() -> Void)?
    var onFavorite: (() -> Void)?
    var onDelete: (() -> Void)?
    var onEdit: (() -> Void)?
    
    var body: some View {
        HStack(spacing: 16) {
            // List icon
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(listIconColor.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Image(systemName: list.icon ?? "list.bullet.clipboard")
                    .font(.title2)
                    .foregroundColor(listIconColor)
            }
            .frame(width: 50, height: 50)
            
            // List info
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Text(list.name)
                        .font(.body.weight(.semibold))
                        .foregroundColor(AppColors.primaryText)
                    
                    if list.isFavorite {
                        Image(systemName: "star.fill")
                            .font(.caption2)
                            .foregroundColor(.yellow)
                    }
                }
                
                HStack(spacing: 12) {
                    Text(list.totalItemsCount == 0 ? "No items" : "\(list.completedItemsCount) of \(list.totalItemsCount) items")
                        .font(AppTheme.footnote)
                        .foregroundColor(AppColors.secondaryText)
                    
                    if let budget = list.budget, list.totalPrice > 0 {
                        Text("$\(list.totalPrice, specifier: "%.2f") / $\(budget, specifier: "%.2f")")
                            .font(AppTheme.caption)
                            .foregroundColor(AppColors.success)
                    }
                }
                
                HStack(spacing: 8) {
                    Text(list.updatedAt.timeAgoDisplay())
                        .font(AppTheme.caption)
                        .foregroundColor(AppColors.tertiaryText)
                    
                    if let location = list.location, !location.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "location.fill")
                                .font(.caption2)
                            Text(location)
                                .font(AppTheme.caption)
                        }
                        .foregroundColor(AppColors.tertiaryText)
                    }
                    
                    if list.dueDate != nil {
                        HStack(spacing: 4) {
                            Image(systemName: "calendar")
                                .font(.caption2)
                            Text(list.dueDate!.formattedDate())
                                .font(AppTheme.caption)
                        }
                        .foregroundColor(AppColors.tertiaryText)
                    }
                }
            }
            
            Spacer()
            
            // Shared indicator
            if !list.sharedWith.isEmpty {
                Image(systemName: "person.2.fill")
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryAccent)
                    .padding(.trailing, 4)
            }
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(AppColors.secondaryAccent)
        }
        .padding()
        .background(AppColors.groupedBackground)
        .cornerRadius(16)
        .contextMenu {
            ContextMenuContent()
        }
    }
    
    private var listIconColor: Color {
        if let colorHex = list.color, let color = Color(hex: colorHex) {
            return color
        }
        return AppColors.primaryAccent
    }
    
    @ViewBuilder
    private func ContextMenuContent() -> some View {
        if let onEdit = onEdit {
            Button(action: {
                HapticFeedback.light()
                onEdit()
            }) {
                Label("Edit", systemImage: "pencil")
            }
        }
        
        if let onShare = onShare {
            Button(action: {
                HapticFeedback.selection()
                onShare()
            }) {
                Label("Share", systemImage: "square.and.arrow.up")
            }
        }
        
        if let onFavorite = onFavorite {
            Button(action: {
                HapticFeedback.selection()
                onFavorite()
            }) {
                Label(
                    list.isFavorite ? "Unfavorite" : "Favorite",
                    systemImage: list.isFavorite ? "star.slash" : "star"
                )
            }
        }
        
        if let onArchive = onArchive {
            Button(action: {
                HapticFeedback.medium()
                onArchive()
            }) {
                Label(
                    list.isArchived ? "Unarchive" : "Archive",
                    systemImage: list.isArchived ? "tray.and.arrow.up" : "archivebox"
                )
            }
        }
        
        if let onDelete = onDelete {
            Divider()
            
            Button(role: .destructive, action: {
                HapticFeedback.error()
                onDelete()
            }) {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

#Preview {
    ListRowView(
        list: ShoppingList(
            name: "Grocery Shopping",
            items: [
                ListItem(name: "Milk", isChecked: true, addedBy: "user1"),
                ListItem(name: "Bread", isChecked: false, addedBy: "user1")
            ],
            createdBy: "user1"
        )
    )
    .padding()
    .background(AppColors.background)
}

