//
//  ArchivedListsView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

struct ArchivedListsView: View {
    @StateObject private var viewModel = ListsViewModel()
    
    var body: some View {
        List {
            if viewModel.archivedLists.isEmpty {
                ContentUnavailableView(
                    "No Archived Lists",
                    systemImage: "archivebox",
                    description: Text("Lists you archive will appear here")
                )
            } else {
                ForEach(viewModel.archivedLists) { list in
                    NavigationLink(value: list) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(list.name)
                                .font(AppTheme.body)
                            
                            Text("Archived \(list.updatedAt.formattedDate())")
                                .font(AppTheme.footnote)
                                .foregroundColor(AppColors.secondaryText)
                        }
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            viewModel.deleteList(list)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                        
                        Button {
                            viewModel.unarchiveList(list)
                        } label: {
                            Label("Reactivate", systemImage: "arrow.uturn.backward")
                        }
                        .tint(AppColors.primaryAccent)
                    }
                }
            }
        }
        .navigationTitle("Archived Lists")
        .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: ShoppingList.self) { list in
                ListDetailView(list: list)
            }
        .onAppear {
            viewModel.loadLists()
        }
    }
}

#Preview {
    NavigationStack {
        ArchivedListsView()
    }
}

