//
//  ListItemRowView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

struct ListItemRowView: View {
    let item: ListItem
    let category: Category?
    let canEdit: Bool
    let canDelete: Bool
    let onToggle: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void
    @State private var showDeleteConfirmation = false
    
    init(item: ListItem, category: Category?, canEdit: Bool = true, canDelete: Bool = true, onToggle: @escaping () -> Void, onEdit: @escaping () -> Void, onDelete: @escaping () -> Void) {
        self.item = item
        self.category = category
        self.canEdit = canEdit
        self.canDelete = canDelete
        self.onToggle = onToggle
        self.onEdit = onEdit
        self.onDelete = onDelete
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Photo thumbnail or placeholder
            if let photoUrl = item.photoUrl, !photoUrl.isEmpty {
                AsyncImage(url: URL(string: photoUrl)) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Image(systemName: "photo")
                        .foregroundColor(AppColors.secondaryText)
                }
                .frame(width: 50, height: 50)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            
            // Toggle
            Button(action: {
                HapticFeedback.selection()
                onToggle()
            }) {
                Image(systemName: item.isChecked ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundColor(item.isChecked ? AppColors.primaryAccent : AppColors.secondaryAccent)
            }
            
            // Item info
            VStack(alignment: .leading, spacing: 6) {
                // Main item name with favorite indicator
                HStack(alignment: .top, spacing: 8) {
                    Text(item.name)
                        .font(AppTheme.body.weight(.medium))
                        .foregroundColor(item.isChecked ? AppColors.secondaryText : AppColors.primaryText)
                        .strikethrough(item.isChecked)
                    
                    if item.isFavorite {
                        Image(systemName: "star.fill")
                            .font(.caption2)
                            .foregroundColor(.yellow)
                    }
                }
                
                // First row: Category, Priority, Quantity
                HStack(spacing: 8) {
                    // Category
                    if let category = category {
                        HStack(spacing: 4) {
                            Circle()
                                .fill(category.color)
                                .frame(width: 6, height: 6)
                            Text(category.name)
                                .font(AppTheme.caption)
                                .foregroundColor(AppColors.secondaryText)
                        }
                    }
                    
                    // Priority
                    if item.priority != .none {
                        PriorityBadge(priority: item.priority)
                    }
                    
                    // Quantity
                    if let quantity = item.quantity {
                        HStack(spacing: 2) {
                            Text("\(quantity, specifier: "%.1f")")
                                .font(AppTheme.caption)
                            if let unit = item.unit {
                                Text(unit)
                                    .font(AppTheme.caption)
                            }
                        }
                        .foregroundColor(AppColors.secondaryText)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(AppColors.secondaryAccent.opacity(0.2))
                        .cornerRadius(6)
                    }
                }
                
                // Second row: Price, Store, Due Date
                HStack(spacing: 8) {
                    // Price
                    if let price = item.price {
                        HStack(spacing: 4) {
                            Image(systemName: "dollarsign.circle.fill")
                                .font(.caption2)
                            Text("$\(price, specifier: "%.2f")")
                                .font(AppTheme.caption.weight(.semibold))
                        }
                        .foregroundColor(AppColors.success)
                    }
                    
                    // Store
                    if let store = item.store, !store.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.caption2)
                            Text(store)
                                .font(AppTheme.caption)
                        }
                        .foregroundColor(AppColors.tertiaryText)
                    }
                    
                    // Due Date
                    if let dueDate = item.dueDate {
                        HStack(spacing: 4) {
                            Image(systemName: "calendar")
                                .font(.caption2)
                            Text(dueDate.formattedDate())
                                .font(AppTheme.caption)
                        }
                        .foregroundColor(isOverdue(dueDate) ? AppColors.error : AppColors.tertiaryText)
                    }
                }
                
                // Notes preview (only if there are no other details to avoid clutter)
                if let notes = item.notes, !notes.isEmpty {
                    Text(notes)
                        .font(AppTheme.caption)
                        .foregroundColor(AppColors.tertiaryText)
                        .lineLimit(1)
                }
            }
            
            Spacer()
        }
        .padding()
        .background(AppColors.groupedBackground)
        .cornerRadius(12)
        .opacity(item.isChecked ? 0.7 : 1.0)
        .contextMenu {
            ContextMenuContent()
        }
        .confirmationDialog("Delete Item", isPresented: $showDeleteConfirmation, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                HapticFeedback.error()
                onDelete()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Are you sure you want to delete this item?")
        }
    }
    
    private func isOverdue(_ date: Date) -> Bool {
        return date < Date() && !item.isChecked
    }
    
    @ViewBuilder
    private func ContextMenuContent() -> some View {
        Button(action: {
            HapticFeedback.selection()
            onToggle()
        }) {
            Label(
                item.isChecked ? "Uncheck" : "Check",
                systemImage: item.isChecked ? "circle" : "checkmark.circle"
            )
        }
        
        if canEdit {
            Button(action: {
                HapticFeedback.light()
                onEdit()
            }) {
                Label("Edit", systemImage: "pencil")
            }
        }
        
        if canDelete {
            Divider()
            
            Button(role: .destructive, action: {
                HapticFeedback.error()
                showDeleteConfirmation = true
            }) {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        ListItemRowView(
            item: ListItem(
                name: "Milk",
                categoryId: nil,
                isChecked: false,
                addedBy: "user1",
                addedAt: Date(),
                checkedAt: nil,
                quantity: 2.0,
                unit: "L",
                notes: nil,
                priority: .high,
                dueDate: nil,
                price: 3.99,
                store: nil,
                photoUrl: nil,
                isFavorite: false
            ),
            category: Category.defaultCategories[0],
            onToggle: {},
            onEdit: {},
            onDelete: {}
        )
        
        ListItemRowView(
            item: ListItem(
                name: "Bread",
                categoryId: nil,
                isChecked: true,
                addedBy: "user1",
                addedAt: Date(),
                checkedAt: Date(),
                quantity: nil,
                unit: nil,
                notes: nil,
                priority: .medium,
                dueDate: nil,
                price: nil,
                store: nil,
                photoUrl: nil,
                isFavorite: false
            ),
            category: Category.defaultCategories[1],
            canEdit: true,
            canDelete: true,
            onToggle: {},
            onEdit: {},
            onDelete: {}
        )
    }
    .padding()
    .background(AppColors.background)
}

