//
//  ListDetailViewModel.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import Foundation
import SwiftUI
import Combine

enum SortOption: String, CaseIterable {
    case category = "Category"
    case alphabetical = "Alphabetical"
    case checkedStatus = "Checked Status"
}

@MainActor
class ListDetailViewModel: ObservableObject {
    @Published var list: ShoppingList
    @Published var items: [ListItem] = []
    @Published var categories: [Category] = []
    @Published var sortOption: SortOption = .category
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var toast: Toast?
    
    private let listService = ListService.shared
    private let authService = AuthService.shared
    
    init(list: ShoppingList) {
        self.list = list
        loadItems()
        loadCategories()
    }
    
    func loadItems() {
        items = list.items
        applySorting()
    }
    
    func loadCategories() {
        guard let userId = authService.currentUser?.id else {
            let stored = UserDefaultsManager.shared.loadArray(Category.self, forKey: Constants.UserDefaultsKeys.categories)
            categories = stored.isEmpty ? Category.defaultCategories : stored
            return
        }
        
        Task {
            #if canImport(Supabase)
            if Constants.useSupabase {
                do {
                    // This will create default categories if user has none
                    let loadedCategories = try await listService.getCategoriesAsync(for: userId)
                    await MainActor.run {
                        // Always use database categories (which will include defaults if created)
                        categories = loadedCategories
                    }
                    return
                } catch {
                    print("Error loading categories: \(error)")
                    // Fallback to local
                    let stored = UserDefaultsManager.shared.loadArray(Category.self, forKey: Constants.UserDefaultsKeys.categories)
                    await MainActor.run {
                        categories = stored.isEmpty ? Category.defaultCategories : stored
                    }
                }
            } else {
                let stored = UserDefaultsManager.shared.loadArray(Category.self, forKey: Constants.UserDefaultsKeys.categories)
                await MainActor.run {
                    categories = stored.isEmpty ? Category.defaultCategories : stored
                }
            }
            #else
            let stored = UserDefaultsManager.shared.loadArray(Category.self, forKey: Constants.UserDefaultsKeys.categories)
            await MainActor.run {
                categories = stored.isEmpty ? Category.defaultCategories : stored
            }
            #endif
        }
    }
    
    func refreshList() {
        Task {
            #if canImport(Supabase)
            if Constants.useSupabase {
                do {
                    if let updated = try await listService.getListWithSupabase(byId: list.id) {
                        await MainActor.run {
                            list = updated
                            loadItems()
                        }
                    }
                    return
                } catch {
                    print("Error refreshing list: \(error)")
                }
            }
            #endif
            if let updated = listService.getList(byId: list.id) {
                await MainActor.run {
                    list = updated
                    loadItems()
                }
            }
        }
    }
    
    func addItem(
        name: String,
        categoryId: String?,
        quantity: Double? = nil,
        unit: String? = nil,
        notes: String? = nil,
        priority: ItemPriority = .none,
        dueDate: Date? = nil,
        price: Double? = nil,
        store: String? = nil
    ) {
        guard let userId = authService.currentUser?.id else { return }
        guard canAddItems() else {
            let errorMsg = "Only the list owner can add items"
            errorMessage = errorMsg
            toast = Toast(message: errorMsg, type: .error)
            return
        }
        
        // Optimistic update
        let tempItem = ListItem(
            name: name,
            categoryId: categoryId,
            isChecked: false,
            addedBy: userId,
            quantity: quantity,
            unit: unit,
            notes: notes,
            priority: priority,
            dueDate: dueDate,
            price: price,
            store: store,
            isFavorite: false
        )
        list.items.append(tempItem)
        items.append(tempItem)
        applySorting()
        
        Task {
            do {
                try await listService.addItemAsync(
                    to: list.id,
                    name: name,
                    categoryId: categoryId,
                    addedBy: userId,
                    quantity: quantity,
                    unit: unit,
                    notes: notes,
                    priority: priority,
                    dueDate: dueDate,
                    price: price,
                    store: store,
                    photoUrl: nil,
                    isFavorite: false
                )
                // Refresh to get the actual item from server with all fields
                refreshList()
                toast = Toast(message: "Item added", type: .success)
            } catch {
                // Rollback optimistic update
                list.items.removeAll(where: { $0.id == tempItem.id })
                items.removeAll(where: { $0.id == tempItem.id })
                applySorting()
                let errorMsg = "Failed to add item: \(error.localizedDescription)"
                errorMessage = errorMsg
                toast = Toast(message: errorMsg, type: .error)
            }
        }
    }
    
    func toggleItem(_ item: ListItem) {
        guard let userId = authService.currentUser?.id else { return }
        guard canToggleItems() else {
            let errorMsg = "You don't have permission to modify this list"
            errorMessage = errorMsg
            toast = Toast(message: errorMsg, type: .error)
            return
        }
        
        let wasChecked = item.isChecked
        let willBeChecked = !item.isChecked
        
        // Optimistic update
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index].isChecked.toggle()
            if items[index].isChecked {
                items[index].checkedAt = Date()
            } else {
                items[index].checkedAt = nil
            }
        }
        if let listIndex = list.items.firstIndex(where: { $0.id == item.id }) {
            list.items[listIndex].isChecked.toggle()
            if list.items[listIndex].isChecked {
                list.items[listIndex].checkedAt = Date()
            } else {
                list.items[listIndex].checkedAt = nil
            }
        }
        applySorting()
        
        Task {
            do {
                try await listService.toggleItemAsync(in: list.id, itemId: item.id, checkedBy: userId)
                
                // Send notification if item was checked (not unchecked) and user is not the owner
                if willBeChecked && !isListOwner() {
                    NotificationService.shared.notifyItemCompleted(
                        listName: list.name,
                        itemName: item.name,
                        completedBy: userId,
                        listOwnerId: list.createdBy
                    )
                }
                
                refreshList()
            } catch {
                // Rollback - refresh from server
                refreshList()
                let errorMsg = "Failed to toggle item: \(error.localizedDescription)"
                errorMessage = errorMsg
                toast = Toast(message: errorMsg, type: .error)
            }
        }
    }
    
    func updateItem(
        _ item: ListItem,
        name: String,
        categoryId: String?,
        quantity: Double? = nil,
        unit: String? = nil,
        notes: String? = nil,
        priority: ItemPriority? = nil,
        dueDate: Date? = nil,
        price: Double? = nil,
        store: String? = nil
    ) {
        guard canEditItems() else {
            let errorMsg = "Only the list owner can edit items"
            errorMessage = errorMsg
            toast = Toast(message: errorMsg, type: .error)
            return
        }
        
        // Optimistic update
        var updatedItem = item
        updatedItem.name = name
        updatedItem.categoryId = categoryId
        if let quantity = quantity { updatedItem.quantity = quantity }
        if let unit = unit { updatedItem.unit = unit }
        if let notes = notes { updatedItem.notes = notes }
        if let priority = priority { updatedItem.priority = priority }
        if let dueDate = dueDate { updatedItem.dueDate = dueDate }
        if let price = price { updatedItem.price = price }
        if let store = store { updatedItem.store = store }
        
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index] = updatedItem
        }
        if let listIndex = list.items.firstIndex(where: { $0.id == item.id }) {
            list.items[listIndex] = updatedItem
        }
        applySorting()
        
        Task {
            do {
                try await listService.updateItemAsync(in: list.id, item: updatedItem)
                refreshList()
                toast = Toast(message: "Item updated", type: .success)
            } catch {
                // Rollback - refresh from server
                refreshList()
                let errorMsg = "Failed to update item: \(error.localizedDescription)"
                errorMessage = errorMsg
                toast = Toast(message: errorMsg, type: .error)
            }
        }
    }
    
    func deleteItem(_ item: ListItem) {
        guard canDeleteItems() else {
            let errorMsg = "Only the list owner can delete items"
            errorMessage = errorMsg
            toast = Toast(message: errorMsg, type: .error)
            return
        }
        
        // Optimistic update
        items.removeAll(where: { $0.id == item.id })
        list.items.removeAll(where: { $0.id == item.id })
        
        Task {
            do {
                try await listService.deleteItemAsync(from: list.id, itemId: item.id)
                refreshList()
                toast = Toast(message: "Item deleted", type: .success)
            } catch {
                // Rollback - refresh from server
                refreshList()
                let errorMsg = "Failed to delete item: \(error.localizedDescription)"
                errorMessage = errorMsg
                toast = Toast(message: errorMsg, type: .error)
            }
        }
    }
    
    func updateListName(_ name: String) {
        // Optimistic update
        list.name = name
        
        Task {
            do {
                try await listService.updateListAsync(list)
                refreshList()
            } catch {
                await MainActor.run {
                    // Rollback - refresh from server
                    refreshList()
                    errorMessage = "Failed to update list: \(error.localizedDescription)"
                }
            }
        }
    }
    
    func applySorting() {
        switch sortOption {
        case .category:
            items.sort { item1, item2 in
                let cat1 = item1.categoryId ?? ""
                let cat2 = item2.categoryId ?? ""
                if cat1 != cat2 {
                    return cat1 < cat2
                }
                return item1.name < item2.name
            }
        case .alphabetical:
            items.sort { $0.name < $1.name }
        case .checkedStatus:
            items.sort { !$0.isChecked && $1.isChecked }
        }
    }
    
    func getCategory(for item: ListItem) -> Category? {
        guard let categoryId = item.categoryId else { return nil }
        return categories.first { $0.id == categoryId }
    }
    
    func canEditList() -> Bool {
        guard let userId = authService.currentUser?.id else { return false }
        return list.createdBy == userId || list.sharedWith.contains(userId)
    }
    
    func isListOwner() -> Bool {
        guard let userId = authService.currentUser?.id else { return false }
        return list.createdBy == userId
    }
    
    func canAddItems() -> Bool {
        // Only list owners can add items
        return isListOwner()
    }
    
    func canEditItems() -> Bool {
        // Only list owners can edit items
        return isListOwner()
    }
    
    func canDeleteItems() -> Bool {
        // Only list owners can delete items
        return isListOwner()
    }
    
    func canToggleItems() -> Bool {
        // Both owners and shared users can toggle items
        guard let userId = authService.currentUser?.id else { return false }
        return list.createdBy == userId || list.sharedWith.contains(userId)
    }
    
    func saveAsTemplate() {
        guard let userId = authService.currentUser?.id, isListOwner() else { return }
        
        Task {
            let itemTemplates = list.items.map { item in
                ItemTemplate(
                    name: item.name,
                    categoryId: item.categoryId,
                    defaultQuantity: item.quantity,
                    defaultUnit: item.unit,
                    userId: userId,
                    isDefault: false
                )
            }
            
            let template = ListTemplate(
                name: list.name,
                description: list.notes,
                icon: list.icon,
                colorHex: list.color,
                userId: userId,
                isDefault: false,
                itemTemplates: itemTemplates
            )
            
            do {
                _ = try await listService.createTemplateAsync(template, userId: userId)
                await MainActor.run {
                    toast = Toast(message: "List saved as template!", type: .success)
                }
            } catch {
                await MainActor.run {
                    toast = Toast(message: "Failed to save template: \(error.localizedDescription)", type: .error)
                }
            }
        }
    }
}

