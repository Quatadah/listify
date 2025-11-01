//
//  ListService.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import Foundation
import Combine

class ListService: ObservableObject {
    static let shared = ListService()
    
    @Published var lists: [ShoppingList] = []
    @Published var sharedLists: [ShoppingList] = []
    
    private let storage = UserDefaultsManager.shared
    
    private init() {
        loadLists()
    }
    
    // MARK: - Lists
    
    func createList(name: String, createdBy userId: String, icon: String? = nil, color: String? = nil) -> ShoppingList {
        // Mock implementation (Supabase version is async - use createListAsync)
        let list = ShoppingList(name: name, createdBy: userId, icon: icon, color: color)
        
        var allLists = storage.loadArray(ShoppingList.self, forKey: Constants.UserDefaultsKeys.shoppingLists)
        allLists.append(list)
        storage.saveArray(allLists, forKey: Constants.UserDefaultsKeys.shoppingLists)
        
        loadLists()
        return list
    }
    
    func createListAsync(name: String, createdBy userId: String, icon: String? = nil, color: String? = nil) async throws -> ShoppingList {
        #if canImport(Supabase)
        if Constants.useSupabase {
            let list = try await createListWithSupabase(name: name, createdBy: userId, icon: icon, color: color)
            await MainActor.run {
                loadLists()
            }
            return list
        }
        #endif
        return createList(name: name, createdBy: userId, icon: icon, color: color)
    }
    
    func updateList(_ list: ShoppingList) {
        var allLists = storage.loadArray(ShoppingList.self, forKey: Constants.UserDefaultsKeys.shoppingLists)
        if let index = allLists.firstIndex(where: { $0.id == list.id }) {
            var updatedList = list
            updatedList.updatedAt = Date()
            allLists[index] = updatedList
            storage.saveArray(allLists, forKey: Constants.UserDefaultsKeys.shoppingLists)
            loadLists()
        }
    }
    
    func updateListAsync(_ list: ShoppingList) async throws {
        #if canImport(Supabase)
        if Constants.useSupabase {
            try await updateListWithSupabase(list)
            await MainActor.run {
                loadLists()
            }
            return
        }
        #endif
        updateList(list)
    }
    
    func deleteList(_ list: ShoppingList) {
        var allLists = storage.loadArray(ShoppingList.self, forKey: Constants.UserDefaultsKeys.shoppingLists)
        allLists.removeAll(where: { $0.id == list.id })
        storage.saveArray(allLists, forKey: Constants.UserDefaultsKeys.shoppingLists)
        loadLists()
    }
    
    func deleteListAsync(_ list: ShoppingList) async throws {
        #if canImport(Supabase)
        if Constants.useSupabase {
            try await deleteListWithSupabase(list)
            await MainActor.run {
                loadLists()
            }
            return
        }
        #endif
        deleteList(list)
    }
    
    func archiveList(_ list: ShoppingList) {
        var updatedList = list
        updatedList.isArchived = true
        updatedList.updatedAt = Date()
        updateList(updatedList)
    }
    
    func archiveListAsync(_ list: ShoppingList) async throws {
        var updatedList = list
        updatedList.isArchived = true
        updatedList.updatedAt = Date()
        try await updateListAsync(updatedList)
    }
    
    func unarchiveList(_ list: ShoppingList) {
        var updatedList = list
        updatedList.isArchived = false
        updatedList.updatedAt = Date()
        updateList(updatedList)
    }
    
    func unarchiveListAsync(_ list: ShoppingList) async throws {
        var updatedList = list
        updatedList.isArchived = false
        updatedList.updatedAt = Date()
        try await updateListAsync(updatedList)
    }
    
    func getList(byId id: String) -> ShoppingList? {
        let allLists = storage.loadArray(ShoppingList.self, forKey: Constants.UserDefaultsKeys.shoppingLists)
        return allLists.first(where: { $0.id == id })
    }
    
    func getLists(for userId: String) -> [ShoppingList] {
        let allLists = storage.loadArray(ShoppingList.self, forKey: Constants.UserDefaultsKeys.shoppingLists)
        return allLists.filter { $0.createdBy == userId && !$0.isArchived }
    }
    
    func loadListsFromSupabase(for userId: String) async throws {
        #if canImport(Supabase)
        if Constants.useSupabase {
            let myLists = try await getListsWithSupabase(for: userId)
            let sharedLists = try await getSharedListsWithSupabase(for: userId)
            
            await MainActor.run {
                self.lists = myLists
                self.sharedLists = sharedLists
            }
            return
        }
        #endif
        loadLists()
    }
    
    func getSharedLists(for userId: String) -> [ShoppingList] {
        let allLists = storage.loadArray(ShoppingList.self, forKey: Constants.UserDefaultsKeys.shoppingLists)
        return allLists.filter { $0.sharedWith.contains(userId) && !$0.isArchived }
    }
    
    func getArchivedLists(for userId: String) -> [ShoppingList] {
        let allLists = storage.loadArray(ShoppingList.self, forKey: Constants.UserDefaultsKeys.shoppingLists)
        return allLists.filter { ($0.createdBy == userId || $0.sharedWith.contains(userId)) && $0.isArchived }
    }
    
    func joinList(shareCode: String, userId: String) -> ShoppingList? {
        let allLists = storage.loadArray(ShoppingList.self, forKey: Constants.UserDefaultsKeys.shoppingLists)
        guard var list = allLists.first(where: { $0.shareCode == shareCode }),
              !list.sharedWith.contains(userId),
              list.createdBy != userId else {
            return nil
        }
        
        list.sharedWith.append(userId)
        updateList(list)
        
        // Notify the list owner that someone joined
        NotificationService.shared.notifyListJoined(
            listName: list.name,
            joinedBy: userId,
            listOwnerId: list.createdBy
        )
        
        return list
    }
    
    func joinListAsync(shareCode: String, userId: String) async throws -> ShoppingList? {
        #if canImport(Supabase)
        if Constants.useSupabase {
            let list = try await joinListWithSupabase(shareCode: shareCode, userId: userId)
            await MainActor.run {
                loadLists()
            }
            return list
        }
        #endif
        return joinList(shareCode: shareCode, userId: userId)
    }
    
    // MARK: - Items
    
    func addItem(to listId: String, name: String, categoryId: String?, addedBy userId: String) {
        guard var list = getList(byId: listId) else { return }
        
        let item = ListItem(name: name, categoryId: categoryId, addedBy: userId)
        list.items.append(item)
        updateList(list)
    }
    
    func addItemAsync(
        to listId: String,
        name: String,
        categoryId: String?,
        addedBy userId: String,
        quantity: Double? = nil,
        unit: String? = nil,
        notes: String? = nil,
        priority: ItemPriority = .none,
        dueDate: Date? = nil,
        price: Double? = nil,
        store: String? = nil,
        photoUrl: String? = nil,
        isFavorite: Bool = false
    ) async throws {
        #if canImport(Supabase)
        if Constants.useSupabase {
            try await addItemWithSupabase(
                to: listId,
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
                photoUrl: photoUrl,
                isFavorite: isFavorite
            )
            return
        }
        #endif
        addItem(to: listId, name: name, categoryId: categoryId, addedBy: userId)
    }
    
    func updateItem(in listId: String, item: ListItem) {
        guard var list = getList(byId: listId) else { return }
        
        if let index = list.items.firstIndex(where: { $0.id == item.id }) {
            list.items[index] = item
            updateList(list)
        }
    }
    
    func updateItemAsync(in listId: String, item: ListItem) async throws {
        #if canImport(Supabase)
        if Constants.useSupabase {
            try await updateItemWithSupabase(in: listId, item: item)
            return
        }
        #endif
        updateItem(in: listId, item: item)
    }
    
    func toggleItem(in listId: String, itemId: String, checkedBy userId: String) {
        guard var list = getList(byId: listId) else { return }
        
        if let index = list.items.firstIndex(where: { $0.id == itemId }) {
            list.items[index].isChecked.toggle()
            if list.items[index].isChecked {
                list.items[index].checkedAt = Date()
            } else {
                list.items[index].checkedAt = nil
            }
            updateList(list)
        }
    }
    
    func toggleItemAsync(in listId: String, itemId: String, checkedBy userId: String) async throws {
        #if canImport(Supabase)
        if Constants.useSupabase {
            guard let list = try await getListWithSupabase(byId: listId),
                  let item = list.items.first(where: { $0.id == itemId }) else {
                return
            }
            var updatedItem = item
            updatedItem.isChecked.toggle()
            if updatedItem.isChecked {
                updatedItem.checkedAt = Date()
            } else {
                updatedItem.checkedAt = nil
            }
            try await updateItemWithSupabase(in: listId, item: updatedItem)
            return
        }
        #endif
        toggleItem(in: listId, itemId: itemId, checkedBy: userId)
    }
    
    func deleteItem(from listId: String, itemId: String) {
        guard var list = getList(byId: listId) else { return }
        
        list.items.removeAll(where: { $0.id == itemId })
        updateList(list)
    }
    
    func deleteItemAsync(from listId: String, itemId: String) async throws {
        #if canImport(Supabase)
        if Constants.useSupabase {
            try await deleteItemWithSupabase(from: listId, itemId: itemId)
            return
        }
        #endif
        deleteItem(from: listId, itemId: itemId)
    }
    
    // MARK: - Sharing
    
    func shareList(_ list: ShoppingList, with userId: String) {
        guard var updatedList = getList(byId: list.id),
              !updatedList.sharedWith.contains(userId),
              updatedList.createdBy != userId else {
            return
        }
        
        updatedList.sharedWith.append(userId)
        updateList(updatedList)
    }
    
    func shareListAsync(_ list: ShoppingList, with userId: String) async throws {
        #if canImport(Supabase)
        if Constants.useSupabase {
            try await shareListWithSupabase(list, with: userId)
            await MainActor.run {
                loadLists()
            }
            return
        }
        #endif
        shareList(list, with: userId)
    }
    
    // MARK: - Private Helpers
    
    func loadLists() {
        let allLists = storage.loadArray(ShoppingList.self, forKey: Constants.UserDefaultsKeys.shoppingLists)
        
        if let currentUserId = AuthService.shared.currentUser?.id {
            lists = allLists.filter { $0.createdBy == currentUserId && !$0.isArchived }
            sharedLists = allLists.filter { $0.sharedWith.contains(currentUserId) && !$0.isArchived }
        }
    }
    
    func refreshLists() async {
        guard let userId = AuthService.shared.currentUser?.id else { return }
        
        #if canImport(Supabase)
        if Constants.useSupabase {
            do {
                try await loadListsFromSupabase(for: userId)
            } catch {
                print("Error refreshing lists: \(error)")
            }
            return
        }
        #endif
        loadLists()
    }
    
    // MARK: - Categories
    
    func createCategoryAsync(_ category: Category, userId: String) async throws -> Category {
        #if canImport(Supabase)
        if Constants.useSupabase {
            return try await createCategoryWithSupabase(category, userId: userId)
        }
        #endif
        var categories = storage.loadArray(Category.self, forKey: Constants.UserDefaultsKeys.categories)
        categories.append(category)
        storage.saveArray(categories, forKey: Constants.UserDefaultsKeys.categories)
        return category
    }
    
    func updateCategoryAsync(_ category: Category) async throws {
        #if canImport(Supabase)
        if Constants.useSupabase {
            try await updateCategoryWithSupabase(category)
            return
        }
        #endif
        var categories = storage.loadArray(Category.self, forKey: Constants.UserDefaultsKeys.categories)
        if let index = categories.firstIndex(where: { $0.id == category.id }) {
            categories[index] = category
            storage.saveArray(categories, forKey: Constants.UserDefaultsKeys.categories)
        }
    }
    
    func deleteCategoryAsync(_ category: Category) async throws {
        #if canImport(Supabase)
        if Constants.useSupabase {
            try await deleteCategoryWithSupabase(category)
            return
        }
        #endif
        var categories = storage.loadArray(Category.self, forKey: Constants.UserDefaultsKeys.categories)
        categories.removeAll(where: { $0.id == category.id })
        storage.saveArray(categories, forKey: Constants.UserDefaultsKeys.categories)
    }
    
    func getCategoriesAsync(for userId: String) async throws -> [Category] {
        #if canImport(Supabase)
        if Constants.useSupabase {
            return try await getCategoriesWithSupabase(for: userId)
        }
        #endif
        let stored = storage.loadArray(Category.self, forKey: Constants.UserDefaultsKeys.categories)
        return stored.isEmpty ? Category.defaultCategories : stored
    }
    
    // MARK: - Invites
    
    func sendInviteAsync(listId: String, recipientId: String, senderId: String) async throws {
        #if canImport(Supabase)
        if Constants.useSupabase {
            try await sendInviteWithSupabase(listId: listId, recipientId: recipientId, senderId: senderId)
            return
        }
        #endif
        // Local implementation would go here
    }
    
    func getInvitesAsync(for userId: String) async throws -> [ListInvite] {
        #if canImport(Supabase)
        if Constants.useSupabase {
            return try await getInvitesWithSupabase(for: userId)
        }
        #endif
        return []
    }
    
    func acceptInviteAsync(inviteId: String, userId: String) async throws {
        #if canImport(Supabase)
        if Constants.useSupabase {
            try await acceptInviteWithSupabase(inviteId: inviteId, userId: userId)
            await MainActor.run {
                loadLists()
            }
            return
        }
        #endif
        // Local implementation would go here
    }
    
    func declineInviteAsync(inviteId: String, userId: String) async throws {
        #if canImport(Supabase)
        if Constants.useSupabase {
            try await declineInviteWithSupabase(inviteId: inviteId, userId: userId)
            return
        }
        #endif
        // Local implementation would go here
    }
    
    // MARK: - Templates
    
    func createTemplateAsync(_ template: ListTemplate, userId: String) async throws -> ListTemplate {
        #if canImport(Supabase)
        if Constants.useSupabase {
            return try await createTemplateWithSupabase(template, userId: userId)
        }
        #endif
        // Local implementation would go here
        return template
    }
    
    func getTemplatesAsync(for userId: String) async throws -> [ListTemplate] {
        #if canImport(Supabase)
        if Constants.useSupabase {
            return try await getTemplatesWithSupabase(for: userId)
        }
        #endif
        // Return default templates for local
        return ListTemplate.defaultTemplates
    }
    
    func deleteTemplateAsync(_ template: ListTemplate) async throws {
        #if canImport(Supabase)
        if Constants.useSupabase {
            try await deleteTemplateWithSupabase(template)
            return
        }
        #endif
        // Local implementation would go here
    }
}

