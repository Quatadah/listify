//
//  ListService+Supabase.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import Foundation
import Combine

#if canImport(Supabase)
import Supabase

extension ListService {
    // MARK: - Supabase Lists Operations
    
    func createListWithSupabase(name: String, createdBy userId: String, icon: String? = nil, color: String? = nil) async throws -> ShoppingList {
        let supabase = SupabaseService.shared.client
        
        guard UUID(uuidString: userId) != nil else {
            throw ListError.invalidUserId
        }
        
        // Generate share code in uppercase for consistency
        let shareCode = UUID().uuidString.uppercased()
        
        var listData: [String: AnyJSON] = [
            "name": AnyJSON.string(name),
            "created_by": AnyJSON.string(userId),
            "share_code": AnyJSON.string(shareCode),
            "is_archived": AnyJSON.bool(false)
        ]
        
        // Add optional icon and color
        if let icon = icon {
            listData["icon"] = AnyJSON.string(icon)
        } else {
            listData["icon"] = AnyJSON.null
        }
        
        if let color = color {
            listData["color_hex"] = AnyJSON.string(color)
        } else {
            listData["color_hex"] = AnyJSON.null
        }
        
        let response: [ShoppingListDB] = try await supabase
            .from("shopping_lists")
            .insert(listData)
            .select()
            .execute()
            .value
        
        guard let dbList = response.first else {
            throw ListError.creationFailed
        }
        
        let list = dbList.toShoppingList()
        
        // Note: Don't call loadLists() here as it loads from UserDefaults
        // The ViewModel will sync with service after creation
        
        return list
    }
    
    func updateListWithSupabase(_ list: ShoppingList) async throws {
        let supabase = SupabaseService.shared.client
        
        guard let listId = UUID(uuidString: list.id) else {
            throw ListError.invalidListId
        }
        
        var updateData: [String: AnyJSON] = [
            "name": AnyJSON.string(list.name),
            "is_archived": AnyJSON.bool(list.isArchived),
            "updated_at": AnyJSON.string(ISO8601DateFormatter().string(from: Date())),
            "is_favorite": AnyJSON.bool(list.isFavorite),
            "reminder_enabled": AnyJSON.bool(list.reminderEnabled)
        ]
        
        // Add optional fields
        if let icon = list.icon {
            updateData["icon"] = AnyJSON.string(icon)
        } else {
            updateData["icon"] = AnyJSON.null
        }
        
        if let color = list.color {
            updateData["color_hex"] = AnyJSON.string(color)
        } else {
            updateData["color_hex"] = AnyJSON.null
        }
        
        if let dueDate = list.dueDate {
            updateData["due_date"] = AnyJSON.string(ISO8601DateFormatter().string(from: dueDate))
        } else {
            updateData["due_date"] = AnyJSON.null
        }
        
        if let budget = list.budget {
            updateData["budget"] = AnyJSON.double(budget)
        } else {
            updateData["budget"] = AnyJSON.null
        }
        
        if let location = list.location {
            updateData["location"] = AnyJSON.string(location)
        } else {
            updateData["location"] = AnyJSON.null
        }
        
        if let notes = list.notes {
            updateData["notes"] = AnyJSON.string(notes)
        } else {
            updateData["notes"] = AnyJSON.null
        }
        
        if let reminderDate = list.reminderDate {
            updateData["reminder_date"] = AnyJSON.string(ISO8601DateFormatter().string(from: reminderDate))
        } else {
            updateData["reminder_date"] = AnyJSON.null
        }
        
        try await supabase
            .from("shopping_lists")
            .update(updateData)
            .eq("id", value: listId)
            .execute()
        
        await MainActor.run {
            self.loadLists()
        }
    }
    
    func deleteListWithSupabase(_ list: ShoppingList) async throws {
        let supabase = SupabaseService.shared.client
        
        guard let listId = UUID(uuidString: list.id) else {
            throw ListError.invalidListId
        }
        
        try await supabase
            .from("shopping_lists")
            .delete()
            .eq("id", value: listId)
            .execute()
        
        await MainActor.run {
            self.loadLists()
        }
    }
    
    func getListsWithSupabase(for userId: String) async throws -> [ShoppingList] {
        let supabase = SupabaseService.shared.client
        
        guard UUID(uuidString: userId) != nil else {
            throw ListError.invalidUserId
        }
        
        let response: [ShoppingListDB] = try await supabase
            .from("shopping_lists")
            .select()
            .eq("created_by", value: userId)
            .eq("is_archived", value: false)
            .order("updated_at", ascending: false)
            .execute()
            .value
        
        var lists = response.map { $0.toShoppingList() }
        
        // Load items and shared users for each list
        for index in lists.indices {
            // Load items
            let items = try await getItemsWithSupabase(for: lists[index].id)
            lists[index].items = items
            
            // Load shared users
            let shares: [ListShareDB] = try await supabase
                .from("list_shares")
                .select()
                .eq("list_id", value: lists[index].id)
                .execute()
                .value
            lists[index].sharedWith = shares.map { $0.userId.uuidString }
        }
        
        return lists
    }
    
    func getSharedListsWithSupabase(for userId: String) async throws -> [ShoppingList] {
        let supabase = SupabaseService.shared.client
        
        guard UUID(uuidString: userId) != nil else {
            throw ListError.invalidUserId
        }
        
        // Get lists where user is in list_shares
        let sharesResponse: [ListShareDB] = try await supabase
            .from("list_shares")
            .select()
            .eq("user_id", value: userId)
            .execute()
            .value
        
        let listIds = sharesResponse.map { $0.listId }
        
        guard !listIds.isEmpty else { return [] }
        
        let response: [ShoppingListDB] = try await supabase
            .from("shopping_lists")
            .select()
            .in("id", values: listIds.map { $0.uuidString })
            .eq("is_archived", value: false)
            .order("updated_at", ascending: false)
            .execute()
            .value
        
        var lists = response.map { $0.toShoppingList() }
        
        // Load items and shared users for each list
        for index in lists.indices {
            // Load items
            let items = try await getItemsWithSupabase(for: lists[index].id)
            lists[index].items = items
            
            // Load shared users
            let shares: [ListShareDB] = try await supabase
                .from("list_shares")
                .select()
                .eq("list_id", value: lists[index].id)
                .execute()
                .value
            lists[index].sharedWith = shares.map { $0.userId.uuidString }
        }
        
        return lists
    }
    
    func getListWithSupabase(byId id: String) async throws -> ShoppingList? {
        let supabase = SupabaseService.shared.client
        
        guard let listId = UUID(uuidString: id) else {
            return nil
        }
        
        let response: [ShoppingListDB] = try await supabase
            .from("shopping_lists")
            .select()
            .eq("id", value: listId)
            .execute()
            .value
        
        guard let dbList = response.first else {
            return nil
        }
        
        var list = dbList.toShoppingList()
        
        // Load items for this list
        let items = try await getItemsWithSupabase(for: id)
        list.items = items
        
        // Load shared users
        let shares: [ListShareDB] = try await supabase
            .from("list_shares")
            .select()
            .eq("list_id", value: listId)
            .execute()
            .value
        
        list.sharedWith = shares.map { $0.userId.uuidString }
        
        return list
    }
    
    // MARK: - Supabase Items Operations
    
    func addItemWithSupabase(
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
        let supabase = SupabaseService.shared.client
        
        guard UUID(uuidString: listId) != nil,
              UUID(uuidString: userId) != nil else {
            throw ListError.invalidId
        }
        
        var itemData: [String: AnyJSON] = [
            "list_id": AnyJSON.string(listId),
            "name": AnyJSON.string(name),
            "added_by": AnyJSON.string(userId),
            "is_checked": AnyJSON.bool(false),
            "priority": AnyJSON.string(priority.rawValue),
            "is_favorite": AnyJSON.bool(isFavorite)
        ]
        
        // Add category if provided (categories should exist in DB, created when loading)
        if let categoryId = categoryId {
            guard UUID(uuidString: categoryId) != nil else {
                throw ListError.invalidId
            }
            itemData["category_id"] = AnyJSON.string(categoryId)
        }
        
        // Add optional fields
        if let quantity = quantity {
            itemData["quantity"] = AnyJSON.double(quantity)
        }
        if let unit = unit {
            itemData["unit"] = AnyJSON.string(unit)
        }
        if let notes = notes {
            itemData["notes"] = AnyJSON.string(notes)
        }
        if let dueDate = dueDate {
            itemData["due_date"] = AnyJSON.string(ISO8601DateFormatter().string(from: dueDate))
        }
        if let price = price {
            itemData["price"] = AnyJSON.double(price)
        }
        if let store = store {
            itemData["store"] = AnyJSON.string(store)
        }
        if let photoUrl = photoUrl {
            itemData["photo_url"] = AnyJSON.string(photoUrl)
        }
        
        try await supabase
            .from("list_items")
            .insert(itemData)
            .execute()
    }
    
    func updateItemWithSupabase(in listId: String, item: ListItem) async throws {
        let supabase = SupabaseService.shared.client
        
        guard let itemId = UUID(uuidString: item.id) else {
            throw ListError.invalidId
        }
        
        var updateData: [String: AnyJSON] = [
            "name": AnyJSON.string(item.name),
            "is_checked": AnyJSON.bool(item.isChecked),
            "priority": AnyJSON.string(item.priority.rawValue),
            "is_favorite": AnyJSON.bool(item.isFavorite)
        ]
        
        // Update category if provided (categories should exist in DB, created when loading)
        if let categoryId = item.categoryId {
            guard UUID(uuidString: categoryId) != nil else {
                throw ListError.invalidId
            }
            updateData["category_id"] = AnyJSON.string(categoryId)
        } else {
            updateData["category_id"] = AnyJSON.null
        }
        
        if let checkedAt = item.checkedAt {
            updateData["checked_at"] = AnyJSON.string(ISO8601DateFormatter().string(from: checkedAt))
        } else {
            updateData["checked_at"] = AnyJSON.null
        }
        
        // Update optional fields
        if let quantity = item.quantity {
            updateData["quantity"] = AnyJSON.double(quantity)
        } else {
            updateData["quantity"] = AnyJSON.null
        }
        
        if let unit = item.unit {
            updateData["unit"] = AnyJSON.string(unit)
        } else {
            updateData["unit"] = AnyJSON.null
        }
        
        if let notes = item.notes {
            updateData["notes"] = AnyJSON.string(notes)
        } else {
            updateData["notes"] = AnyJSON.null
        }
        
        if let dueDate = item.dueDate {
            updateData["due_date"] = AnyJSON.string(ISO8601DateFormatter().string(from: dueDate))
        } else {
            updateData["due_date"] = AnyJSON.null
        }
        
        if let price = item.price {
            updateData["price"] = AnyJSON.double(price)
        } else {
            updateData["price"] = AnyJSON.null
        }
        
        if let store = item.store {
            updateData["store"] = AnyJSON.string(store)
        } else {
            updateData["store"] = AnyJSON.null
        }
        
        if let photoUrl = item.photoUrl {
            updateData["photo_url"] = AnyJSON.string(photoUrl)
        } else {
            updateData["photo_url"] = AnyJSON.null
        }
        
        try await supabase
            .from("list_items")
            .update(updateData)
            .eq("id", value: itemId)
            .execute()
    }
    
    func deleteItemWithSupabase(from listId: String, itemId: String) async throws {
        let supabase = SupabaseService.shared.client
        
        guard let itemIdUUID = UUID(uuidString: itemId) else {
            throw ListError.invalidId
        }
        
        try await supabase
            .from("list_items")
            .delete()
            .eq("id", value: itemIdUUID)
            .execute()
    }
    
    func getItemsWithSupabase(for listId: String) async throws -> [ListItem] {
        let supabase = SupabaseService.shared.client
        
        guard UUID(uuidString: listId) != nil else {
            return []
        }
        
        let response: [ListItemDB] = try await supabase
            .from("list_items")
            .select()
            .eq("list_id", value: listId)
            .order("added_at", ascending: true)
            .execute()
            .value
        
        return response.map { $0.toListItem() }
    }
    
    // MARK: - Supabase Sharing Operations
    
    func shareListWithSupabase(_ list: ShoppingList, with userId: String) async throws {
        let supabase = SupabaseService.shared.client
        
        guard UUID(uuidString: list.id) != nil,
              UUID(uuidString: userId) != nil else {
            throw ListError.invalidId
        }
        
        let shareData: [String: AnyJSON] = [
            "list_id": AnyJSON.string(list.id),
            "user_id": AnyJSON.string(userId)
        ]
        
        try await supabase
            .from("list_shares")
            .insert(shareData)
            .execute()
    }
    
    func joinListWithSupabase(shareCode: String, userId: String) async throws -> ShoppingList? {
        let supabase = SupabaseService.shared.client
        
        guard UUID(uuidString: userId) != nil else {
            throw ListError.invalidUserId
        }
        
        // Normalize share code (trim and uppercase for consistency)
        let normalizedShareCode = shareCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        
        // Find list by share code (try both original and normalized)
        var response: [ShoppingListDB] = try await supabase
            .from("shopping_lists")
            .select()
            .eq("share_code", value: normalizedShareCode)
            .execute()
            .value
        
        // If not found with normalized, try original
        if response.isEmpty {
            response = try await supabase
                .from("shopping_lists")
                .select()
                .eq("share_code", value: shareCode.trimmingCharacters(in: .whitespacesAndNewlines))
                .execute()
                .value
        }
        
        guard let dbList = response.first else {
            // If still not found, the list doesn't exist or share code doesn't match
            print("DEBUG: No list found with share code: '\(shareCode)' (normalized: '\(normalizedShareCode)')")
            return nil
        }
        
        // Prevent users from joining their own lists
        guard dbList.createdBy.uuidString != userId else {
            print("DEBUG: User cannot join their own list")
            return nil
        }
        
        // Check if already shared
        let existingShares: [ListShareDB] = try await supabase
            .from("list_shares")
            .select()
            .eq("list_id", value: dbList.id)
            .eq("user_id", value: userId)
            .execute()
            .value
        
        guard existingShares.isEmpty else {
            // Already shared, just return the list
            print("DEBUG: User already has access to this list")
            return dbList.toShoppingList()
        }
        
        // Create share - user is adding themselves to the shared list
        let shareData: [String: AnyJSON] = [
            "list_id": AnyJSON.string(dbList.id.uuidString),
            "user_id": AnyJSON.string(userId)
        ]
        
        do {
            try await supabase
                .from("list_shares")
                .insert(shareData)
                .execute()
            print("DEBUG: Successfully created share entry for list \(dbList.id) and user \(userId)")
        } catch {
            print("DEBUG: Error inserting share: \(error.localizedDescription)")
            // Check if it was created anyway (race condition)
            let recheck: [ListShareDB] = try await supabase
                .from("list_shares")
                .select()
                .eq("list_id", value: dbList.id)
                .eq("user_id", value: userId)
                .execute()
                .value
            
            if recheck.isEmpty {
                throw error
            }
            // Otherwise, it was created by another request, continue
        }
        
        // Notify the list owner that someone joined
        let list = dbList.toShoppingList()
        NotificationService.shared.notifyListJoined(
            listName: list.name,
            joinedBy: userId,
            listOwnerId: list.createdBy
        )
        
        return list
    }
    
    // MARK: - Supabase Category Operations
    
    func createCategoryWithSupabase(_ category: Category, userId: String) async throws -> Category {
        let supabase = SupabaseService.shared.client
        
        guard UUID(uuidString: userId) != nil else {
            throw ListError.invalidUserId
        }
        
        let categoryData: [String: AnyJSON] = [
            "name": AnyJSON.string(category.name),
            "color_hex": AnyJSON.string(category.colorHex),
            "user_id": AnyJSON.string(userId)
        ]
        
        let response: [CategoryDB] = try await supabase
            .from("categories")
            .insert(categoryData)
            .select()
            .execute()
            .value
        
        guard let dbCategory = response.first else {
            throw ListError.creationFailed
        }
        
        return dbCategory.toCategory()
    }
    
    func updateCategoryWithSupabase(_ category: Category) async throws {
        let supabase = SupabaseService.shared.client
        
        guard let categoryId = UUID(uuidString: category.id) else {
            throw ListError.invalidId
        }
        
        let updateData: [String: AnyJSON] = [
            "name": AnyJSON.string(category.name),
            "color_hex": AnyJSON.string(category.colorHex)
        ]
        
        try await supabase
            .from("categories")
            .update(updateData)
            .eq("id", value: categoryId)
            .execute()
    }
    
    func deleteCategoryWithSupabase(_ category: Category) async throws {
        let supabase = SupabaseService.shared.client
        
        guard let categoryId = UUID(uuidString: category.id) else {
            throw ListError.invalidId
        }
        
        try await supabase
            .from("categories")
            .delete()
            .eq("id", value: categoryId)
            .execute()
    }
    
    func getCategoriesWithSupabase(for userId: String) async throws -> [Category] {
        let supabase = SupabaseService.shared.client
        
        guard UUID(uuidString: userId) != nil else {
            throw ListError.invalidUserId
        }
        
        let response: [CategoryDB] = try await supabase
            .from("categories")
            .select()
            .eq("user_id", value: userId)
            .order("created_at", ascending: true)
            .execute()
            .value
        
        var categories = response.map { $0.toCategory() }
        
        // If user has no categories, create default categories
        if categories.isEmpty {
            for defaultCategory in Category.defaultCategories {
                do {
                    let created = try await createCategoryWithSupabase(defaultCategory, userId: userId)
                    categories.append(created)
                } catch {
                    // If creation fails, continue with next category
                    print("Failed to create default category \(defaultCategory.name): \(error)")
                }
            }
        }
        
        return categories
    }
    
    // MARK: - Supabase Invite Operations
    
    func sendInviteWithSupabase(listId: String, recipientId: String, senderId: String) async throws {
        let supabase = SupabaseService.shared.client
        
        guard UUID(uuidString: listId) != nil,
              UUID(uuidString: recipientId) != nil,
              UUID(uuidString: senderId) != nil else {
            throw ListError.invalidId
        }
        
        // Check if list exists and sender is owner
        guard let list = try await getListWithSupabase(byId: listId),
              list.createdBy == senderId else {
            throw ListError.invalidListId
        }
        
        // Check if already shared or invited
        let existingShares: [ListShareDB] = try await supabase
            .from("list_shares")
            .select()
            .eq("list_id", value: listId)
            .eq("user_id", value: recipientId)
            .execute()
            .value
        
        guard existingShares.isEmpty else {
            throw ListError.creationFailed // Already shared
        }
        
        // Check for pending invite
        let existingInvites: [ListInviteDB] = try await supabase
            .from("list_invites")
            .select()
            .eq("list_id", value: listId)
            .eq("recipient_id", value: recipientId)
            .eq("status", value: "pending")
            .execute()
            .value
        
        guard existingInvites.isEmpty else {
            throw ListError.creationFailed // Invite already pending
        }
        
        let inviteData: [String: AnyJSON] = [
            "list_id": AnyJSON.string(listId),
            "sender_id": AnyJSON.string(senderId),
            "recipient_id": AnyJSON.string(recipientId),
            "status": AnyJSON.string("pending")
        ]
        
        try await supabase
            .from("list_invites")
            .insert(inviteData)
            .execute()
    }
    
    func getInvitesWithSupabase(for userId: String) async throws -> [ListInvite] {
        let supabase = SupabaseService.shared.client
        
        guard UUID(uuidString: userId) != nil else {
            throw ListError.invalidUserId
        }
        
        // Get invites where user is recipient
        let response: [ListInviteDB] = try await supabase
            .from("list_invites")
            .select()
            .eq("recipient_id", value: userId)
            .eq("status", value: "pending")
            .order("created_at", ascending: false)
            .execute()
            .value
        
        var invites: [ListInvite] = []
        for inviteDB in response {
            // Get list name
            if let list = try? await getListWithSupabase(byId: inviteDB.listId.uuidString) {
                // Get sender name
                let senderName = AuthService.shared.getUser(byId: inviteDB.senderId.uuidString)?.displayName ?? "Unknown"
                
                invites.append(ListInvite(
                    id: inviteDB.id.uuidString,
                    listId: inviteDB.listId.uuidString,
                    listName: list.name,
                    senderId: inviteDB.senderId.uuidString,
                    senderName: senderName,
                    recipientId: inviteDB.recipientId.uuidString,
                    sentAt: inviteDB.createdAt,
                    status: .pending
                ))
            }
        }
        
        return invites
    }
    
    func acceptInviteWithSupabase(inviteId: String, userId: String) async throws {
        let supabase = SupabaseService.shared.client
        
        guard let inviteUUID = UUID(uuidString: inviteId),
              UUID(uuidString: userId) != nil else {
            throw ListError.invalidId
        }
        
        // Get invite
        let inviteResponse: [ListInviteDB] = try await supabase
            .from("list_invites")
            .select()
            .eq("id", value: inviteUUID)
            .eq("recipient_id", value: userId)
            .eq("status", value: "pending")
            .execute()
            .value
        
        guard let invite = inviteResponse.first else {
            throw ListError.notFound
        }
        
        // Update invite status
        try await supabase
            .from("list_invites")
            .update(["status": AnyJSON.string("accepted")])
            .eq("id", value: inviteUUID)
            .execute()
        
        // Create share entry
        let shareData: [String: AnyJSON] = [
            "list_id": AnyJSON.string(invite.listId.uuidString),
            "user_id": AnyJSON.string(userId)
        ]
        
        try await supabase
            .from("list_shares")
            .insert(shareData)
            .execute()
    }
    
    func declineInviteWithSupabase(inviteId: String, userId: String) async throws {
        let supabase = SupabaseService.shared.client
        
        guard let inviteUUID = UUID(uuidString: inviteId),
              UUID(uuidString: userId) != nil else {
            throw ListError.invalidId
        }
        
        // Update invite status
        try await supabase
            .from("list_invites")
            .update(["status": AnyJSON.string("declined")])
            .eq("id", value: inviteUUID)
            .eq("recipient_id", value: userId)
            .execute()
    }
    
    // MARK: - Supabase Template Operations
    
    func createTemplateWithSupabase(_ template: ListTemplate, userId: String) async throws -> ListTemplate {
        let supabase = SupabaseService.shared.client
        
        guard UUID(uuidString: userId) != nil else {
            throw ListError.invalidUserId
        }
        
        let templateData: [String: AnyJSON] = [
            "name": AnyJSON.string(template.name),
            "description": AnyJSON.string(template.description ?? ""),
            "icon": template.icon != nil ? AnyJSON.string(template.icon!) : AnyJSON.null,
            "color_hex": template.colorHex != nil ? AnyJSON.string(template.colorHex!) : AnyJSON.null,
            "user_id": AnyJSON.string(userId),
            "is_default": AnyJSON.bool(false)
        ]
        
        let response: [ListTemplateDB] = try await supabase
            .from("list_templates")
            .insert(templateData)
            .select()
            .execute()
            .value
        
        guard let dbTemplate = response.first else {
            throw ListError.creationFailed
        }
        
        // Create item templates if provided
        if !template.itemTemplates.isEmpty {
            for itemTemplate in template.itemTemplates {
                let itemData: [String: AnyJSON] = [
                    "name": AnyJSON.string(itemTemplate.name),
                    "category_id": itemTemplate.categoryId != nil ? AnyJSON.string(itemTemplate.categoryId!) : AnyJSON.null,
                    "default_quantity": itemTemplate.defaultQuantity != nil ? AnyJSON.double(itemTemplate.defaultQuantity!) : AnyJSON.null,
                    "default_unit": itemTemplate.defaultUnit != nil ? AnyJSON.string(itemTemplate.defaultUnit!) : AnyJSON.null,
                    "user_id": AnyJSON.string(userId),
                    "is_default": AnyJSON.bool(false)
                ]
                
                // Note: We'd need a link table or add template_id to item_templates
                // For now, we'll store item templates separately
                _ = try? await supabase
                    .from("item_templates")
                    .insert(itemData)
                    .execute()
            }
        }
        
        return dbTemplate.toListTemplate()
    }
    
    func getTemplatesWithSupabase(for userId: String) async throws -> [ListTemplate] {
        let supabase = SupabaseService.shared.client
        
        guard UUID(uuidString: userId) != nil else {
            throw ListError.invalidUserId
        }
        
        // Get user's templates and default templates
        // First get user templates
        let userTemplates: [ListTemplateDB] = try await supabase
            .from("list_templates")
            .select()
            .eq("user_id", value: userId)
            .execute()
            .value
        
        // Then get default templates
        let defaultTemplates: [ListTemplateDB] = try await supabase
            .from("list_templates")
            .select()
            .eq("is_default", value: true)
            .execute()
            .value
        
        // Combine and sort
        let response = (userTemplates + defaultTemplates)
            .sorted { first, second in
                if first.isDefault != second.isDefault {
                    return first.isDefault // Defaults first
                }
                return first.createdAt > second.createdAt
            }
        
        return response.map { $0.toListTemplate() }
    }
    
    func deleteTemplateWithSupabase(_ template: ListTemplate) async throws {
        let supabase = SupabaseService.shared.client
        
        guard let templateId = UUID(uuidString: template.id) else {
            throw ListError.invalidId
        }
        
        try await supabase
            .from("list_templates")
            .delete()
            .eq("id", value: templateId)
            .execute()
    }
}
#endif

// MARK: - Database Models

struct ShoppingListDB: Codable {
    let id: UUID
    let name: String
    let createdBy: UUID
    let shareCode: String
    let isArchived: Bool
    let createdAt: Date
    let updatedAt: Date
    
    // New enhanced fields
    let icon: String?
    let colorHex: String?
    let dueDate: Date?
    let budget: Double?
    let location: String?
    let notes: String?
    let isFavorite: Bool?
    let reminderEnabled: Bool?
    let reminderDate: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case createdBy = "created_by"
        case shareCode = "share_code"
        case isArchived = "is_archived"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case icon
        case colorHex = "color_hex"
        case dueDate = "due_date"
        case budget
        case location
        case notes
        case isFavorite = "is_favorite"
        case reminderEnabled = "reminder_enabled"
        case reminderDate = "reminder_date"
    }
    
    func toShoppingList() -> ShoppingList {
        ShoppingList(
            id: id.uuidString,
            name: name,
            items: [], // Items loaded separately
            createdBy: createdBy.uuidString,
            sharedWith: [], // Shared users loaded separately
            createdAt: createdAt,
            updatedAt: updatedAt,
            isArchived: isArchived,
            shareCode: shareCode,
            icon: icon,
            color: colorHex,
            dueDate: dueDate,
            budget: budget,
            location: location,
            notes: notes,
            isFavorite: isFavorite ?? false,
            reminderEnabled: reminderEnabled ?? false,
            reminderDate: reminderDate
        )
    }
}

struct ListItemDB: Codable {
    let id: UUID
    let listId: UUID
    let name: String
    let categoryId: UUID?
    let isChecked: Bool
    let addedBy: UUID
    let checkedAt: Date?
    let addedAt: Date
    
    // New enhanced fields
    let quantity: Double?
    let unit: String?
    let notes: String?
    let priority: String?
    let dueDate: Date?
    let price: Double?
    let store: String?
    let photoUrl: String?
    let isFavorite: Bool?
    
    enum CodingKeys: String, CodingKey {
        case id
        case listId = "list_id"
        case name
        case categoryId = "category_id"
        case isChecked = "is_checked"
        case addedBy = "added_by"
        case checkedAt = "checked_at"
        case addedAt = "added_at"
        case quantity
        case unit
        case notes
        case priority
        case dueDate = "due_date"
        case price
        case store
        case photoUrl = "photo_url"
        case isFavorite = "is_favorite"
    }
    
    func toListItem() -> ListItem {
        ListItem(
            id: id.uuidString,
            name: name,
            categoryId: categoryId?.uuidString,
            isChecked: isChecked,
            addedBy: addedBy.uuidString,
            addedAt: addedAt,
            checkedAt: checkedAt,
            quantity: quantity,
            unit: unit,
            notes: notes,
            priority: ItemPriority(rawValue: priority ?? "none") ?? .none,
            dueDate: dueDate,
            price: price,
            store: store,
            photoUrl: photoUrl,
            isFavorite: isFavorite ?? false
        )
    }
}

struct ListShareDB: Codable {
    let id: UUID
    let listId: UUID
    let userId: UUID
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case listId = "list_id"
        case userId = "user_id"
        case createdAt = "created_at"
    }
}

struct CategoryDB: Codable {
    let id: UUID
    let name: String
    let colorHex: String
    let userId: UUID?
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case colorHex = "color_hex"
        case userId = "user_id"
        case createdAt = "created_at"
    }
    
    func toCategory() -> Category {
        Category(
            id: id.uuidString,
            name: name,
            colorHex: colorHex
        )
    }
}

struct ListInviteDB: Codable {
    let id: UUID
    let listId: UUID
    let senderId: UUID
    let recipientId: UUID
    let status: String
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case listId = "list_id"
        case senderId = "sender_id"
        case recipientId = "recipient_id"
        case status
        case createdAt = "created_at"
    }
}

struct ListTemplateDB: Codable {
    let id: UUID
    let name: String
    let description: String?
    let icon: String?
    let colorHex: String?
    let userId: UUID?
    let isDefault: Bool
    let createdAt: Date
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
        case icon
        case colorHex = "color_hex"
        case userId = "user_id"
        case isDefault = "is_default"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    func toListTemplate() -> ListTemplate {
        ListTemplate(
            id: id.uuidString,
            name: name,
            description: description,
            icon: icon,
            colorHex: colorHex,
            userId: userId?.uuidString,
            isDefault: isDefault,
            itemTemplates: [], // Item templates loaded separately if needed
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}

struct ItemTemplateDB: Codable {
    let id: UUID
    let name: String
    let categoryId: UUID?
    let defaultQuantity: Double?
    let defaultUnit: String?
    let userId: UUID?
    let isDefault: Bool
    let usageCount: Int
    let createdAt: Date
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case categoryId = "category_id"
        case defaultQuantity = "default_quantity"
        case defaultUnit = "default_unit"
        case userId = "user_id"
        case isDefault = "is_default"
        case usageCount = "usage_count"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    func toItemTemplate() -> ItemTemplate {
        ItemTemplate(
            id: id.uuidString,
            name: name,
            categoryId: categoryId?.uuidString,
            defaultQuantity: defaultQuantity,
            defaultUnit: defaultUnit,
            userId: userId?.uuidString,
            isDefault: isDefault,
            usageCount: usageCount,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}

enum ListError: LocalizedError {
    case invalidUserId
    case invalidListId
    case invalidId
    case creationFailed
    case notFound
    
    var errorDescription: String? {
        switch self {
        case .invalidUserId:
            return "Invalid user ID"
        case .invalidListId:
            return "Invalid list ID"
        case .invalidId:
            return "Invalid ID"
        case .creationFailed:
            return "Failed to create list"
        case .notFound:
            return "List not found"
        }
    }
}

