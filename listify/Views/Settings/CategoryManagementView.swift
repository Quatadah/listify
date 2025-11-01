//
//  CategoryManagementView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI
import Foundation

struct CategoryManagementView: View {
    @State private var categories: [Category] = []
    @State private var showAddCategory = false
    @State private var editingCategory: Category?
    
    var body: some View {
        List {
            ForEach(categories) { category in
                HStack {
                    Circle()
                        .fill(category.color)
                        .frame(width: 20, height: 20)
                    
                    Text(category.name)
                        .font(AppTheme.body)
                    
                    Spacer()
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button(role: .destructive) {
                        deleteCategory(category)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                    
                    Button {
                        editingCategory = category
                    } label: {
                        Label("Edit", systemImage: "pencil")
                    }
                    .tint(AppColors.primaryAccent)
                }
            }
        }
        .navigationTitle("Categories")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    showAddCategory = true
                }) {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showAddCategory) {
            AddEditCategorySheet(category: nil) { category in
                addCategory(category)
            }
        }
        .sheet(isPresented: Binding(
            get: { editingCategory != nil },
            set: { if !$0 { editingCategory = nil } }
        )) {
            if let category = editingCategory {
                AddEditCategorySheet(category: category) { updatedCategory in
                    updateCategory(updatedCategory)
                }
            }
        }
        .onAppear {
            loadCategories()
        }
    }
    
    private func loadCategories() {
        guard let userId = AuthService.shared.currentUser?.id else {
            let storage = UserDefaultsManager.shared
            let stored = storage.loadArray(Category.self, forKey: Constants.UserDefaultsKeys.categories)
            categories = stored.isEmpty ? Category.defaultCategories : stored
            return
        }
        
        Task {
            #if canImport(Supabase)
            if Constants.useSupabase {
                do {
                    // This will create default categories if user has none
                    let loadedCategories = try await ListService.shared.getCategoriesAsync(for: userId)
                    await MainActor.run {
                        // Always use database categories (which will include defaults if created)
                        categories = loadedCategories
                    }
                    return
                } catch {
                    print("Error loading categories: \(error)")
                    // Fallback to local
                    let storage = UserDefaultsManager.shared
                    let stored = storage.loadArray(Category.self, forKey: Constants.UserDefaultsKeys.categories)
                    await MainActor.run {
                        categories = stored.isEmpty ? Category.defaultCategories : stored
                    }
                }
            } else {
                let storage = UserDefaultsManager.shared
                let stored = storage.loadArray(Category.self, forKey: Constants.UserDefaultsKeys.categories)
                await MainActor.run {
                    categories = stored.isEmpty ? Category.defaultCategories : stored
                }
            }
            #else
            let storage = UserDefaultsManager.shared
            let stored = storage.loadArray(Category.self, forKey: Constants.UserDefaultsKeys.categories)
            await MainActor.run {
                categories = stored.isEmpty ? Category.defaultCategories : stored
            }
            #endif
        }
    }
    
    private func addCategory(_ category: Category) {
        guard let userId = AuthService.shared.currentUser?.id else {
            categories.append(category)
            saveCategories()
            return
        }
        
        // Optimistic update
        categories.append(category)
        
        Task {
            do {
                let createdCategory = try await ListService.shared.createCategoryAsync(category, userId: userId)
                await MainActor.run {
                    // Replace with server version
                    if let index = categories.firstIndex(where: { $0.id == category.id }) {
                        categories[index] = createdCategory
                    }
                }
            } catch {
                await MainActor.run {
                    // Rollback
                    categories.removeAll(where: { $0.id == category.id })
                    // Fallback to local save
                    saveCategories()
                }
            }
        }
    }
    
    private func updateCategory(_ category: Category) {
        // Optimistic update
        if let index = categories.firstIndex(where: { $0.id == category.id }) {
            categories[index] = category
        }
        
        Task {
            do {
                try await ListService.shared.updateCategoryAsync(category)
            } catch {
                await MainActor.run {
                    // Rollback - reload
                    loadCategories()
                }
            }
        }
    }
    
    private func deleteCategory(_ category: Category) {
        // Optimistic update
        let deletedCategory = category
        categories.removeAll(where: { $0.id == category.id })
        
        Task {
            do {
                try await ListService.shared.deleteCategoryAsync(category)
            } catch {
                await MainActor.run {
                    // Rollback
                    categories.append(deletedCategory)
                    categories.sort { $0.name < $1.name }
                }
            }
        }
    }
    
    private func saveCategories() {
        let storage = UserDefaultsManager.shared
        storage.saveArray(categories, forKey: Constants.UserDefaultsKeys.categories)
    }
}

struct AddEditCategorySheet: View {
    @Environment(\.dismiss) var dismiss
    let category: Category?
    let onSave: (Category) -> Void
    
    @State private var name: String
    @State private var colorHex: String
    @State private var selectedColor: Color
    
    let presetColors: [(String, Color)] = [
        ("#007AFF", Color(hex: "#007AFF") ?? .blue),
        ("#34C759", Color(hex: "#34C759") ?? .green),
        ("#FF3B30", Color(hex: "#FF3B30") ?? .red),
        ("#FF9500", Color(hex: "#FF9500") ?? .orange),
        ("#FFCC00", Color(hex: "#FFCC00") ?? .yellow),
        ("#5856D6", Color(hex: "#5856D6") ?? .purple),
        ("#5AC8FA", Color(hex: "#5AC8FA") ?? .cyan),
        ("#AF52DE", Color(hex: "#AF52DE") ?? .purple)
    ]
    
    init(category: Category?, onSave: @escaping (Category) -> Void) {
        self.category = category
        self.onSave = onSave
        let defaultColorHex = category?.colorHex ?? "#007AFF"
        _name = State(initialValue: category?.name ?? "")
        _colorHex = State(initialValue: defaultColorHex)
        _selectedColor = State(initialValue: Color(hex: defaultColorHex) ?? .blue)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Category Name", text: $name)
                }
                
                Section("Color") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 16) {
                        ForEach(presetColors, id: \.0) { hex, color in
                            Button(action: {
                                colorHex = hex
                                selectedColor = color
                            }) {
                                Circle()
                                    .fill(color)
                                    .frame(width: 50, height: 50)
                                    .overlay(
                                        Circle()
                                            .stroke(colorHex == hex ? AppColors.primaryText : Color.clear, lineWidth: 3)
                                    )
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
            .navigationTitle(category == nil ? "Add Category" : "Edit Category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        let newCategory = Category(id: category?.id ?? UUID().uuidString, name: name, colorHex: colorHex)
                        onSave(newCategory)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        CategoryManagementView()
    }
}

