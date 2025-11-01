//
//  ListDetailView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI
import Combine

struct ListDetailView: View {
    @StateObject private var viewModel: ListDetailViewModel
    @State private var showAddItem = false
    @State private var showShareList = false
    @State private var showEditItem: ListItem?
    
    init(list: ShoppingList) {
        _viewModel = StateObject(wrappedValue: ListDetailViewModel(list: list))
    }
    
    var body: some View {
        ZStack {
            if viewModel.items.isEmpty {
                // Enhanced empty state
                VStack(spacing: 24) {
                    Image(systemName: "cart.badge.plus")
                        .font(.system(size: 80))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AppColors.primaryAccent, AppColors.secondaryAccent],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    VStack(spacing: 8) {
                        Text("No Items Yet")
                            .font(AppTheme.title2)
                            .foregroundColor(AppColors.primaryText)
                        
                        Text("Tap the + button to add items to this list")
                            .font(AppTheme.subheadline)
                            .foregroundColor(AppColors.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(32)
                .background(AppColors.groupedBackground)
                .cornerRadius(24)
                .padding(40)
                .transition(.scale.combined(with: .opacity))
            } else {
                ScrollView {
                    LazyVStack(spacing: 16) {
                        // Progress bar
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Progress")
                                    .font(AppTheme.subheadline)
                                    .foregroundColor(AppColors.secondaryText)
                                Spacer()
                                Text(viewModel.list.totalItemsCount == 0 ? "No items" : "\(viewModel.list.completedItemsCount) / \(viewModel.list.totalItemsCount)")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(AppColors.primaryAccent)
                            }
                            
                            GeometryReader { geometry in
                                ZStack(alignment: .leading) {
                                    Rectangle()
                                        .fill(AppColors.secondaryAccent.opacity(0.2))
                                        .frame(height: 10)
                                        .cornerRadius(5)
                                    
                                    Rectangle()
                                        .fill(
                                            LinearGradient(
                                                colors: [AppColors.primaryAccent, AppColors.secondaryAccent],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .frame(width: geometry.size.width * viewModel.list.progressPercentage, height: 10)
                                        .cornerRadius(5)
                                        .animation(AppTheme.smoothSpring, value: viewModel.list.progressPercentage)
                                }
                            }
                            .frame(height: 10)
                        }
                        .padding()
                        .background(AppColors.groupedBackground)
                        .cornerRadius(16)
                        .padding(.horizontal, AppTheme.standardPadding)
                        
                        // Items list with animations
                        ForEach(Array(viewModel.items.enumerated()), id: \.element.id) { index, item in
                            ListItemRowView(
                                item: item,
                                category: viewModel.getCategory(for: item),
                                canEdit: viewModel.canEditItems(),
                                canDelete: viewModel.canDeleteItems(),
                                onToggle: {
                                    HapticFeedback.selection()
                                    viewModel.toggleItem(item)
                                },
                                onEdit: {
                                    showEditItem = item
                                },
                                onDelete: {
                                    viewModel.deleteItem(item)
                                }
                            )
                            .padding(.horizontal, AppTheme.standardPadding)
                            .transition(.move(edge: .leading).combined(with: .opacity))
                            .animation(
                                AppTheme.defaultSpring.delay(Double(index) * 0.05),
                                value: viewModel.items.count
                            )
                        }
                    }
                    .padding(.vertical)
                }
                .refreshable {
                    viewModel.refreshList()
                    // Give time for async operations to complete
                    try? await Task.sleep(nanoseconds: 1_000_000_000)
                }
            }
            
            // Floating action button (only for owners)
            if viewModel.canAddItems() {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        FloatingActionButton(icon: "plus") {
                            showAddItem = true
                        }
                        .padding()
                    }
                }
            }
        }
        .navigationTitle(viewModel.list.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                HStack(spacing: 16) {
                    SortMenu(selectedSort: $viewModel.sortOption)
                        .onChange(of: viewModel.sortOption) { _, _ in
                            viewModel.applySorting()
                        }
                    
                    if viewModel.isListOwner() {
                        Menu {
                            Button(action: {
                                showShareList = true
                            }) {
                                Label("Share List", systemImage: "square.and.arrow.up")
                            }
                            
                            Button(action: {
                                viewModel.saveAsTemplate()
                            }) {
                                Label("Save as Template", systemImage: "doc.on.doc")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                    } else {
                        Button(action: {
                            showShareList = true
                        }) {
                            Image(systemName: "square.and.arrow.up")
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showAddItem) {
            AddItemSheet(listId: viewModel.list.id, viewModel: viewModel)
        }
        .sheet(isPresented: Binding(
            get: { showEditItem != nil },
            set: { if !$0 { showEditItem = nil } }
        )) {
            if let item = showEditItem {
                EditItemSheet(item: item, viewModel: viewModel)
            }
        }
        .sheet(isPresented: $showShareList) {
            ShareListView(list: viewModel.list)
        }
        .onAppear {
            viewModel.refreshList()
        }
        .toast($viewModel.toast)
    }
}

#Preview {
    NavigationStack {
        ListDetailView(list: ShoppingList(
            name: "Grocery Shopping",
            items: [
                ListItem(name: "Milk", categoryId: "1", isChecked: false, addedBy: "user1"),
                ListItem(name: "Bread", categoryId: "2", isChecked: true, addedBy: "user1")
            ],
            createdBy: "user1"
        ))
    }
}


