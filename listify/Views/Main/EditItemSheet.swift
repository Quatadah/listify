//
//  EditItemSheet.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI
import Combine

struct EditItemSheet: View {
    @Environment(\.dismiss) var dismiss
    let item: ListItem
    @ObservedObject var viewModel: ListDetailViewModel
    @State private var itemName: String
    @State private var selectedCategoryId: String?
    @State private var quantity: Double?
    @State private var unit: String?
    @State private var notes: String
    @State private var priority: ItemPriority
    @State private var dueDate: Date?
    @State private var price: Double?
    @State private var store: String
    @State private var showDueDatePicker = false
    
    init(item: ListItem, viewModel: ListDetailViewModel) {
        self.item = item
        self.viewModel = viewModel
        _itemName = State(initialValue: item.name)
        _selectedCategoryId = State(initialValue: item.categoryId)
        _quantity = State(initialValue: item.quantity)
        _unit = State(initialValue: item.unit)
        _notes = State(initialValue: item.notes ?? "")
        _priority = State(initialValue: item.priority)
        _dueDate = State(initialValue: item.dueDate)
        _price = State(initialValue: item.price)
        _store = State(initialValue: item.store ?? "")
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Item name field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Item Name")
                            .font(AppTheme.subheadline)
                            .foregroundColor(AppColors.secondaryText)
                        
                        TextField("Enter item name", text: $itemName)
                            .textFieldStyle(.plain)
                            .font(AppTheme.body)
                            .padding(12)
                            .background(AppColors.groupedBackground)
                            .cornerRadius(8)
                    }
                    .padding(.horizontal, AppTheme.standardPadding)
                    .padding(.top, 8)
                    
                    // Category picker
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Category")
                            .font(AppTheme.subheadline)
                            .foregroundColor(AppColors.secondaryText)
                        
                        CategoryPicker(
                            selectedCategoryId: $selectedCategoryId,
                            categories: viewModel.categories
                        )
                    }
                    .padding(.horizontal, AppTheme.standardPadding)
                    
                    // Quantity and Unit
                    ItemQuantityView(quantity: $quantity, unit: $unit)
                        .padding(.horizontal, AppTheme.standardPadding)
                    
                    // Priority
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Priority")
                            .font(AppTheme.subheadline)
                            .foregroundColor(AppColors.secondaryText)
                        
                        Picker("Priority", selection: $priority) {
                            ForEach(ItemPriority.allCases, id: \.self) { priorityOption in
                                Text(priorityOption.displayName).tag(priorityOption)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .padding(.horizontal, AppTheme.standardPadding)
                    
                    // Due Date
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Due Date (Optional)")
                            .font(AppTheme.subheadline)
                            .foregroundColor(AppColors.secondaryText)
                        
                        HStack {
                            if let dueDate = dueDate {
                                Text(dueDate.formatted(date: .abbreviated, time: .omitted))
                                    .font(AppTheme.body)
                                    .foregroundColor(AppColors.primaryText)
                                Spacer()
                                Button(action: {
                                    self.dueDate = nil
                                }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(AppColors.secondaryText)
                                }
                            } else {
                                Button(action: {
                                    showDueDatePicker = true
                                }) {
                                    HStack {
                                        Text("Select date")
                                            .foregroundColor(AppColors.secondaryText)
                                        Spacer()
                                        Image(systemName: "calendar")
                                            .foregroundColor(AppColors.secondaryText)
                                    }
                                }
                            }
                        }
                        .padding(12)
                        .background(AppColors.groupedBackground)
                        .cornerRadius(8)
                    }
                    .padding(.horizontal, AppTheme.standardPadding)
                    
                    // Price
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Price (Optional)")
                            .font(AppTheme.subheadline)
                            .foregroundColor(AppColors.secondaryText)
                        
                        TextField("0.00", value: $price, format: .currency(code: "USD"))
                            .keyboardType(.decimalPad)
                            .textFieldStyle(.roundedBorder)
                    }
                    .padding(.horizontal, AppTheme.standardPadding)
                    
                    // Store
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Store (Optional)")
                            .font(AppTheme.subheadline)
                            .foregroundColor(AppColors.secondaryText)
                        
                        TextField("Store name", text: $store)
                            .textFieldStyle(.roundedBorder)
                    }
                    .padding(.horizontal, AppTheme.standardPadding)
                    
                    // Notes
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Notes (Optional)")
                            .font(AppTheme.subheadline)
                            .foregroundColor(AppColors.secondaryText)
                        
                        TextField("Additional notes...", text: $notes, axis: .vertical)
                            .textFieldStyle(.plain)
                            .padding(12)
                            .background(AppColors.groupedBackground)
                            .cornerRadius(8)
                            .lineLimit(3...6)
                    }
                    .padding(.horizontal, AppTheme.standardPadding)
                    
                    Spacer()
                        .frame(height: 20)
                }
            }
            .background(AppColors.background)
            .navigationTitle("Edit Item")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showDueDatePicker) {
                NavigationStack {
                    DatePicker(
                        "Due Date",
                        selection: Binding(
                            get: { dueDate ?? Date() },
                            set: { dueDate = $0 }
                        ),
                        displayedComponents: .date
                    )
                    .datePickerStyle(.graphical)
                    .navigationTitle("Select Due Date")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button("Done") {
                                showDueDatePicker = false
                            }
                        }
                    }
                }
                .presentationDetents([.medium])
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        HapticFeedback.light()
                        dismiss()
                    }
                    .foregroundColor(AppColors.primaryAccent)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        guard !itemName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                        HapticFeedback.success()
                        viewModel.updateItem(
                            item,
                            name: itemName.trimmingCharacters(in: .whitespaces),
                            categoryId: selectedCategoryId,
                            quantity: quantity,
                            unit: unit,
                            notes: notes.isEmpty ? nil : notes,
                            priority: priority,
                            dueDate: dueDate,
                            price: price,
                            store: store.isEmpty ? nil : store
                        )
                        dismiss()
                    }
                    .foregroundColor(AppColors.primaryAccent)
                    .fontWeight(.semibold)
                    .disabled(itemName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

#Preview {
    EditItemSheet(
        item: ListItem(name: "Test Item", addedBy: "user1"),
        viewModel: ListDetailViewModel(list: ShoppingList(name: "Test", createdBy: "user1"))
    )
}

