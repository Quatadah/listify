//
//  TemplatesView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

struct TemplatesView: View {
    @StateObject private var viewModel = TemplatesViewModel()
    @State private var showCreateTemplate = false
    @State private var selectedList: ShoppingList?
    
    var body: some View {
        NavigationStack {
            ZStack {
                if viewModel.templates.isEmpty {
                    VStack(spacing: 24) {
                        Image(systemName: "doc.on.doc.fill")
                            .font(.system(size: 80))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [AppColors.primaryAccent, AppColors.secondaryAccent],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        VStack(spacing: 8) {
                            Text("No Templates")
                                .font(AppTheme.title2)
                                .foregroundColor(AppColors.primaryText)
                            
                            Text("Create templates to quickly create new lists")
                                .font(AppTheme.subheadline)
                                .foregroundColor(AppColors.secondaryText)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .padding(40)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(viewModel.templates) { template in
                                TemplateRowView(template: template, viewModel: viewModel)
                                    .padding(.horizontal, AppTheme.standardPadding)
                            }
                        }
                        .padding(.vertical)
                    }
                    .refreshable {
                        await viewModel.loadTemplates()
                    }
                }
            }
            .navigationTitle("Templates")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showCreateTemplate = true
                    }) {
                        Image(systemName: "plus")
                    }
                    .foregroundColor(AppColors.primaryAccent)
                }
            }
            .onAppear {
                Task {
                    await viewModel.loadTemplates()
                }
            }
            .sheet(isPresented: $showCreateTemplate) {
                CreateTemplateView(viewModel: viewModel)
            }
            .toast($viewModel.toast)
        }
    }
}

struct TemplateRowView: View {
    let template: ListTemplate
    @ObservedObject var viewModel: TemplatesViewModel
    @State private var showDeleteConfirmation = false
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            if let icon = template.icon {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(template.colorHex != nil ? Color(hex: template.colorHex!) : AppColors.primaryAccent)
                    .frame(width: 40, height: 40)
                    .background((template.colorHex != nil ? Color(hex: template.colorHex!) : AppColors.primaryAccent).opacity(0.1))
                    .clipShape(Circle())
            } else {
                Image(systemName: "doc.text.fill")
                    .font(.title2)
                    .foregroundColor(AppColors.primaryAccent)
                    .frame(width: 40, height: 40)
                    .background(AppColors.primaryAccent.opacity(0.1))
                    .clipShape(Circle())
            }
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(template.name)
                        .font(AppTheme.body.weight(.semibold))
                        .foregroundColor(AppColors.primaryText)
                    
                    if template.isDefault {
                        Text("Default")
                            .font(.caption2)
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(AppColors.secondaryAccent)
                            .cornerRadius(4)
                    }
                }
                
                if let description = template.description, !description.isEmpty {
                    Text(description)
                        .font(AppTheme.caption)
                        .foregroundColor(AppColors.secondaryText)
                        .lineLimit(2)
                }
                
                if !template.itemTemplates.isEmpty {
                    Text("\(template.itemTemplates.count) items")
                        .font(.caption2)
                        .foregroundColor(AppColors.tertiaryText)
                }
            }
            
            Spacer()
            
            // Actions
            if !template.isDefault {
                Button(action: {
                    showDeleteConfirmation = true
                }) {
                    Image(systemName: "trash")
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }
        }
        .padding()
        .background(AppColors.groupedBackground)
        .cornerRadius(12)
        .contextMenu {
            if !template.isDefault {
                Button(role: .destructive, action: {
                    showDeleteConfirmation = true
                }) {
                    Label("Delete", systemImage: "trash")
                }
            }
        }
        .alert("Delete Template", isPresented: $showDeleteConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                Task {
                    await viewModel.deleteTemplate(template)
                }
            }
        } message: {
            Text("Are you sure you want to delete this template? This action cannot be undone.")
        }
    }
}

struct CreateTemplateView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: TemplatesViewModel
    @StateObject private var listsViewModel = ListsViewModel()
    @State private var selectedListId: String?
    @State private var templateName = ""
    @State private var templateDescription = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Template Name", text: $templateName)
                    TextField("Description (Optional)", text: $templateDescription, axis: .vertical)
                        .lineLimit(3...6)
                } header: {
                    Text("Template Info")
                }
                
                Section {
                    if listsViewModel.myLists.isEmpty {
                        Text("You need to create a list first to save it as a template")
                            .foregroundColor(AppColors.secondaryText)
                            .font(AppTheme.caption)
                    } else {
                        Picker("Base List", selection: $selectedListId) {
                            Text("Select a list").tag(nil as String?)
                            ForEach(listsViewModel.myLists) { list in
                                Text(list.name).tag(list.id as String?)
                            }
                        }
                    }
                } header: {
                    Text("Select List to Save as Template")
                } footer: {
                    Text("The items from this list will be saved as a template")
                }
            }
            .navigationTitle("Create Template")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Create") {
                        Task {
                            if let listId = selectedListId,
                               let list = listsViewModel.myLists.first(where: { $0.id == listId }) {
                                await viewModel.createTemplateFromList(
                                    list: list,
                                    name: templateName.isEmpty ? list.name : templateName,
                                    description: templateDescription.isEmpty ? nil : templateDescription
                                )
                                dismiss()
                            }
                        }
                    }
                    .disabled(templateName.isEmpty || selectedListId == nil || listsViewModel.myLists.isEmpty)
                }
            }
            .onAppear {
                Task {
                    await listsViewModel.loadLists()
                }
            }
        }
    }
}

@MainActor
class TemplatesViewModel: ObservableObject {
    @Published var templates: [ListTemplate] = []
    @Published var toast: Toast?
    
    private let listService = ListService.shared
    private let authService = AuthService.shared
    
    func loadTemplates() async {
        guard let userId = authService.currentUser?.id else { return }
        
        do {
            templates = try await listService.getTemplatesAsync(for: userId)
        } catch {
            toast = Toast(message: "Failed to load templates: \(error.localizedDescription)", type: .error)
        }
    }
    
    func createTemplateFromList(list: ShoppingList, name: String, description: String?) async {
        guard let userId = authService.currentUser?.id else { return }
        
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
            name: name,
            description: description,
            icon: list.icon,
            colorHex: list.color,
            userId: userId,
            isDefault: false,
            itemTemplates: itemTemplates
        )
        
        do {
            _ = try await listService.createTemplateAsync(template, userId: userId)
            await loadTemplates()
            toast = Toast(message: "Template created successfully!", type: .success)
        } catch {
            toast = Toast(message: "Failed to create template: \(error.localizedDescription)", type: .error)
        }
    }
    
    func deleteTemplate(_ template: ListTemplate) async {
        do {
            try await listService.deleteTemplateAsync(template)
            templates.removeAll { $0.id == template.id }
            toast = Toast(message: "Template deleted", type: .success)
        } catch {
            toast = Toast(message: "Failed to delete template: \(error.localizedDescription)", type: .error)
        }
    }
}


#Preview {
    TemplatesView()
}

