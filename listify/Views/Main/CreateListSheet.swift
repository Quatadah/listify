//
//  CreateListSheet.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

struct CreateListSheet: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: ListsViewModel
    @StateObject private var templatesViewModel = TemplatesViewModel()
    @State private var listName = ""
    @State private var isCreating = false
    @State private var showTemplatePicker = false
    @State private var selectedTemplate: ListTemplate?
    @State private var showIconPicker = false
    @State private var selectedIcon = "list.bullet.clipboard"
    @State private var selectedColor: String? = "#007AFF"
    
    init(viewModel: ListsViewModel? = nil) {
        if let viewModel = viewModel {
            self._viewModel = ObservedObject(wrappedValue: viewModel)
        } else {
            self._viewModel = ObservedObject(wrappedValue: ListsViewModel())
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("List Name")
                        .font(AppTheme.subheadline)
                        .foregroundColor(AppColors.secondaryText)
                    
                    TextField("Enter list name", text: $listName)
                        .textFieldStyle(.roundedBorder)
                        .font(AppTheme.body)
                        .disabled(isCreating)
                }
                .padding()
                
                // Icon Selection
                VStack(alignment: .leading, spacing: 8) {
                    Text("Icon")
                        .font(AppTheme.subheadline)
                        .foregroundColor(AppColors.secondaryText)
                    
                    Button(action: {
                        showIconPicker = true
                    }) {
                        HStack {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(iconColor.opacity(0.2))
                                    .frame(width: 50, height: 50)
                                
                                Image(systemName: selectedIcon)
                                    .font(.title3)
                                    .foregroundColor(iconColor)
                            }
                            
                            Text("Change Icon")
                                .foregroundColor(AppColors.primaryText)
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(AppColors.secondaryText)
                        }
                        .padding(12)
                        .background(AppColors.groupedBackground)
                        .cornerRadius(8)
                    }
                    .disabled(isCreating)
                }
                .padding(.horizontal)
                
                // Template Selection
                VStack(alignment: .leading, spacing: 8) {
                    Text("Start from Template (Optional)")
                        .font(AppTheme.subheadline)
                        .foregroundColor(AppColors.secondaryText)
                    
                    Button(action: {
                        showTemplatePicker = true
                    }) {
                        HStack {
                            if let template = selectedTemplate {
                                if let icon = template.icon {
                                    Image(systemName: icon)
                                        .foregroundColor(template.colorHex != nil ? Color(hex: template.colorHex!) : AppColors.primaryAccent)
                                }
                                Text(template.name)
                                    .foregroundColor(AppColors.primaryText)
                            } else {
                                Text("Select a template")
                                    .foregroundColor(AppColors.secondaryText)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(AppColors.secondaryText)
                        }
                        .padding(12)
                        .background(AppColors.groupedBackground)
                        .cornerRadius(8)
                    }
                    .disabled(isCreating)
                }
                .padding(.horizontal)
                
                Spacer()
            }
            .navigationTitle("Create New List")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(AppColors.primaryAccent)
                    .disabled(isCreating)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    if isCreating {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle())
                    } else {
                        Button("Create") {
                            createList()
                        }
                        .foregroundColor(AppColors.primaryAccent)
                        .fontWeight(.semibold)
                        .disabled(listName.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
            }
            .sheet(isPresented: $showTemplatePicker) {
                TemplatePickerView(selectedTemplate: $selectedTemplate, viewModel: templatesViewModel, selectedIcon: $selectedIcon, selectedColor: $selectedColor)
            }
            .sheet(isPresented: $showIconPicker) {
                IconPickerView(selectedIcon: $selectedIcon, selectedColor: $selectedColor)
            }
            .toast($viewModel.toast)
            .onAppear {
                Task {
                    await templatesViewModel.loadTemplates()
                }
            }
        }
    }
    
    private func createList() {
        guard !listName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        
        let trimmedName = listName.trimmingCharacters(in: .whitespaces)
        isCreating = true
        
        Task {
            do {
                // If template selected, create list from template
                    if let template = selectedTemplate {
                        try await viewModel.createList(name: trimmedName, icon: selectedIcon, color: selectedColor, fromTemplate: template)
                    } else {
                        try await viewModel.createList(name: trimmedName, icon: selectedIcon, color: selectedColor)
                    }
                
                await MainActor.run {
                    isCreating = false
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    isCreating = false
                    // Error toast already shown by viewModel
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

struct TemplatePickerView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var selectedTemplate: ListTemplate?
    @ObservedObject var viewModel: TemplatesViewModel
    @Binding var selectedIcon: String
    @Binding var selectedColor: String?
    
    var body: some View {
        NavigationStack {
            if viewModel.templates.isEmpty {
                VStack(spacing: 24) {
                    Image(systemName: "doc.on.doc")
                        .font(.system(size: 60))
                        .foregroundColor(AppColors.secondaryAccent)
                    Text("No Templates Available")
                        .font(AppTheme.title3)
                        .foregroundColor(AppColors.primaryText)
                }
                .padding(40)
            } else {
                List {
                    ForEach(viewModel.templates) { template in
                        Button(action: {
                            selectedTemplate = template
                            // Update icon and color from template if available
                            if let templateIcon = template.icon {
                                selectedIcon = templateIcon
                            }
                            if let templateColor = template.colorHex {
                                selectedColor = templateColor
                            }
                            dismiss()
                        }) {
                            HStack {
                                if let icon = template.icon {
                                    Image(systemName: icon)
                                        .foregroundColor(template.colorHex != nil ? Color(hex: template.colorHex!) : AppColors.primaryAccent)
                                        .frame(width: 24)
                                }
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(template.name)
                                        .foregroundColor(AppColors.primaryText)
                                        .font(AppTheme.body)
                                    if let description = template.description, !description.isEmpty {
                                        Text(description)
                                            .font(AppTheme.caption)
                                            .foregroundColor(AppColors.secondaryText)
                                            .lineLimit(2)
                                    }
                                }
                                Spacer()
                                if selectedTemplate?.id == template.id {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(AppColors.primaryAccent)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Select Template")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    CreateListSheet()
}

