//
//  SharedListsView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI
import Combine

struct SharedListsView: View {
    @StateObject private var viewModel = ListsViewModel()
    @StateObject private var invitesViewModel = InvitesViewModel()
    @State private var showJoinList = false
    @State private var showInvites = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Pending Invites Section
                    if !invitesViewModel.invites.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Pending Invites")
                                    .font(AppTheme.title3)
                                    .foregroundColor(AppColors.primaryText)
                                Spacer()
                                Button("View All") {
                                    showInvites = true
                                }
                                .font(AppTheme.caption)
                                .foregroundColor(AppColors.primaryAccent)
                            }
                            .padding(.horizontal)
                            
                            ForEach(Array(invitesViewModel.invites.prefix(3))) { invite in
                                InviteRowView(invite: invite, viewModel: invitesViewModel)
                                    .padding(.horizontal)
                            }
                        }
                        .padding(.top)
                    }
                    
                    // Shared Lists Section
                    if viewModel.sharedLists.isEmpty && invitesViewModel.invites.isEmpty {
                        // Empty state
                        VStack(spacing: 20) {
                            Image(systemName: "person.2")
                                .font(.system(size: 60))
                                .foregroundColor(AppColors.secondaryAccent)
                            
                            Text("No Shared Lists")
                                .font(AppTheme.title2)
                                .foregroundColor(AppColors.primaryText)
                            
                            Text("Join lists shared with you or invite others to share their lists")
                                .font(AppTheme.subheadline)
                                .foregroundColor(AppColors.secondaryText)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                            
                            Button(action: {
                                showJoinList = true
                            }) {
                                Text("Join a List")
                            }
                            .buttonStyle(PrimaryButtonStyle())
                            .padding(.horizontal, 40)
                            .padding(.top, 20)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 60)
                    } else {
                        VStack(alignment: .leading, spacing: 12) {
                            if !viewModel.sharedLists.isEmpty {
                                Text("Shared With Me")
                                    .font(AppTheme.title3)
                                    .foregroundColor(AppColors.primaryText)
                                    .padding(.horizontal)
                                
                                ForEach(viewModel.sharedLists) { list in
                                    NavigationLink(value: list) {
                                        ListRowView(list: list)
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Shared Lists")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showJoinList = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(AppColors.primaryAccent)
                    }
                }
            }
            .sheet(isPresented: $showJoinList) {
                JoinListView()
            }
            .sheet(isPresented: $showInvites) {
                InvitesView()
            }
            .navigationDestination(for: ShoppingList.self) { list in
                ListDetailView(list: list)
                    .onDisappear {
                        // Refresh lists when returning from detail view
                        viewModel.loadLists()
                    }
            }
            .onAppear {
                viewModel.loadLists()
                Task {
                    await invitesViewModel.loadInvites()
                }
            }
            .onChange(of: invitesViewModel.invites) { _, _ in
                viewModel.loadLists() // Refresh shared lists when invites change
            }
        }
    }
}

#Preview {
    SharedListsView()
}

