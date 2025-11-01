//
//  ListsViewModel.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class ListsViewModel: ObservableObject {
    @Published var myLists: [ShoppingList] = []
    @Published var sharedLists: [ShoppingList] = []
    @Published var archivedLists: [ShoppingList] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var toast: Toast?
    
    private let listService = ListService.shared
    private let authService = AuthService.shared
    
    init() {
        loadLists()
    }
    
    func loadLists() {
        guard let userId = authService.currentUser?.id else { return }
        
        Task {
            #if canImport(Supabase)
            if Constants.useSupabase {
                do {
                    try await listService.loadListsFromSupabase(for: userId)
                    await MainActor.run {
                        myLists = listService.lists
                        sharedLists = listService.sharedLists
                        archivedLists = listService.getArchivedLists(for: userId)
                    }
                } catch {
                    await MainActor.run {
                        errorMessage = "Failed to load lists: \(error.localizedDescription)"
                    }
                    // Fallback to local
                    await MainActor.run {
                        myLists = listService.getLists(for: userId)
                        sharedLists = listService.getSharedLists(for: userId)
                        archivedLists = listService.getArchivedLists(for: userId)
                    }
                }
                return
            }
            #endif
            await MainActor.run {
                myLists = listService.getLists(for: userId)
                sharedLists = listService.getSharedLists(for: userId)
                archivedLists = listService.getArchivedLists(for: userId)
            }
        }
    }
    
    func createList(name: String, icon: String? = nil, color: String? = nil, fromTemplate template: ListTemplate? = nil) async throws {
        guard let userId = authService.currentUser?.id else {
            throw NSError(domain: "ListsViewModel", code: -1, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }
        
        // Optimistic update
        let tempList = ShoppingList(name: name, createdBy: userId, icon: icon, color: color)
        myLists.insert(tempList, at: 0)
        
        do {
            #if canImport(Supabase)
            if Constants.useSupabase {
                let createdList = try await listService.createListAsync(name: name, createdBy: userId, icon: icon, color: color)
                
                // Add items from template if provided
                if let template = template {
                    for itemTemplate in template.itemTemplates {
                        try? await listService.addItemAsync(
                            to: createdList.id,
                            name: itemTemplate.name,
                            categoryId: itemTemplate.categoryId,
                            addedBy: userId,
                            quantity: itemTemplate.defaultQuantity,
                            unit: itemTemplate.defaultUnit
                        )
                    }
                }
                
                // Refresh lists from Supabase to get the latest data
                try await listService.loadListsFromSupabase(for: userId)
                // Sync with service
                myLists = listService.lists
                sharedLists = listService.sharedLists
                toast = Toast(message: "List created successfully", type: .success)
            } else {
                var createdList = listService.createList(name: name, createdBy: userId, icon: icon, color: color)
                
                // Add items from template locally if provided
                if let template = template {
                    for itemTemplate in template.itemTemplates {
                        listService.addItem(
                            to: createdList.id,
                            name: itemTemplate.name,
                            categoryId: itemTemplate.categoryId,
                            addedBy: userId
                        )
                    }
                    // Reload to get items
                    createdList = listService.getList(byId: createdList.id) ?? createdList
                }
                
                if let index = myLists.firstIndex(where: { $0.id == tempList.id }) {
                    myLists[index] = createdList
                } else {
                    myLists.insert(createdList, at: 0)
                }
                myLists = listService.getLists(for: userId)
                sharedLists = listService.getSharedLists(for: userId)
                toast = Toast(message: "List created successfully", type: .success)
            }
            #else
            var createdList = listService.createList(name: name, createdBy: userId, icon: icon, color: color)
            
            // Add items from template locally if provided
            if let template = template {
                for itemTemplate in template.itemTemplates {
                    listService.addItem(
                        to: createdList.id,
                        name: itemTemplate.name,
                        categoryId: itemTemplate.categoryId,
                        addedBy: userId
                    )
                }
                // Reload to get items
                createdList = listService.getList(byId: createdList.id) ?? createdList
            }
            
            if let index = myLists.firstIndex(where: { $0.id == tempList.id }) {
                myLists[index] = createdList
            } else {
                myLists.insert(createdList, at: 0)
            }
            myLists = listService.getLists(for: userId)
            sharedLists = listService.getSharedLists(for: userId)
            toast = Toast(message: "List created successfully", type: .success)
            #endif
        } catch {
            // Rollback optimistic update
            myLists.removeAll(where: { $0.id == tempList.id })
            let errorMsg = "Failed to create list: \(error.localizedDescription)"
            errorMessage = errorMsg
            toast = Toast(message: errorMsg, type: .error)
            throw error
        }
    }
    
    func deleteList(_ list: ShoppingList) {
        // Optimistic update
        myLists.removeAll(where: { $0.id == list.id })
        sharedLists.removeAll(where: { $0.id == list.id })
        
        Task {
            do {
                try await listService.deleteListAsync(list)
                // Sync with service
                myLists = listService.lists
                sharedLists = listService.sharedLists
                toast = Toast(message: "List deleted successfully", type: .success)
            } catch {
                // Rollback - reload lists
                loadLists()
                let errorMsg = "Failed to delete list: \(error.localizedDescription)"
                errorMessage = errorMsg
                toast = Toast(message: errorMsg, type: .error)
            }
        }
    }
    
    func archiveList(_ list: ShoppingList) {
        // Optimistic update
        var updatedList = list
        updatedList.isArchived = true
        myLists.removeAll(where: { $0.id == list.id })
        sharedLists.removeAll(where: { $0.id == list.id })
        archivedLists.insert(updatedList, at: 0)
        
        Task {
            do {
                try await listService.archiveListAsync(list)
                // Sync with service
                myLists = listService.lists
                sharedLists = listService.sharedLists
                toast = Toast(message: "List archived", type: .success)
            } catch {
                // Rollback - reload lists
                loadLists()
                let errorMsg = "Failed to archive list: \(error.localizedDescription)"
                errorMessage = errorMsg
                toast = Toast(message: errorMsg, type: .error)
            }
        }
    }
    
    func unarchiveList(_ list: ShoppingList) {
        // Optimistic update
        var updatedList = list
        updatedList.isArchived = false
        archivedLists.removeAll(where: { $0.id == list.id })
        myLists.insert(updatedList, at: 0)
        
        Task {
            do {
                try await listService.unarchiveListAsync(list)
                // Sync with service
                myLists = listService.lists
                sharedLists = listService.sharedLists
                toast = Toast(message: "List unarchived", type: .success)
            } catch {
                // Rollback - reload lists
                loadLists()
                let errorMsg = "Failed to unarchive list: \(error.localizedDescription)"
                errorMessage = errorMsg
                toast = Toast(message: errorMsg, type: .error)
            }
        }
    }
}

