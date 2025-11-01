//
//  MyListsView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

struct MyListsView: View {
    @StateObject private var viewModel = ListsViewModel()
    @State private var showCreateList = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                if viewModel.myLists.isEmpty {
                    // Enhanced empty state
                    VStack(spacing: 24) {
                        Image(systemName: "list.bullet.clipboard")
                            .font(.system(size: 80))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [AppColors.primaryAccent, AppColors.secondaryAccent],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        VStack(spacing: 8) {
                            Text("No Lists Yet")
                                .font(AppTheme.title2)
                                .foregroundColor(AppColors.primaryText)
                            
                            Text("Create your first shopping list to get started")
                                .font(AppTheme.subheadline)
                                .foregroundColor(AppColors.secondaryText)
                                .multilineTextAlignment(.center)
                        }
                        
                        Button(action: {
                            HapticFeedback.medium()
                            showCreateList = true
                        }) {
                            Label("Create List", systemImage: "plus.circle.fill")
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        .padding(.horizontal, 32)
                    }
                    .padding(32)
                    .background(AppColors.groupedBackground)
                    .cornerRadius(24)
                    .padding(40)
                    .transition(.scale.combined(with: .opacity))
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(viewModel.myLists) { list in
                                NavigationLink(value: list) {
                                    ListRowView(
                                        list: list,
                                        onShare: {
                                            // Handle share
                                        },
                                        onArchive: {
                                            viewModel.archiveList(list)
                                        },
                                        onFavorite: {
                                            // Handle favorite
                                        },
                                        onDelete: {
                                            viewModel.deleteList(list)
                                        }
                                    )
                                }
                                .buttonStyle(.plain)
                                .padding(.horizontal, AppTheme.standardPadding)
                            }
                        }
                        .padding(.vertical)
                    }
                    .refreshable {
                        viewModel.loadLists()
                        // Give time for async operations to complete
                        try? await Task.sleep(nanoseconds: 1_000_000_000)
                    }
                }
            }
            .navigationTitle("My Lists")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showCreateList = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(AppColors.primaryAccent)
                    }
                }
            }
            .sheet(isPresented: $showCreateList) {
                CreateListSheet(viewModel: viewModel)
            }
            .navigationDestination(for: ShoppingList.self) { list in
                ListDetailView(list: list)
                    .onDisappear {
                        // Refresh lists when returning from detail view
                        viewModel.loadLists()
                    }
            }
            .toast($viewModel.toast)
        }
        .onAppear {
            viewModel.loadLists()
        }
    }
}

#Preview {
    MyListsView()
}


