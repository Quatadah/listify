//
//  InvitesView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI
import Combine

struct InvitesView: View {
    @StateObject private var viewModel = InvitesViewModel()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                if viewModel.invites.isEmpty {
                    VStack(spacing: 24) {
                        Image(systemName: "envelope.badge")
                            .font(.system(size: 80))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [AppColors.primaryAccent, AppColors.secondaryAccent],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        VStack(spacing: 8) {
                            Text("No Invites")
                                .font(AppTheme.title2)
                                .foregroundColor(AppColors.primaryText)
                            
                            Text("You don't have any pending invites")
                                .font(AppTheme.subheadline)
                                .foregroundColor(AppColors.secondaryText)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .padding(40)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(viewModel.invites) { invite in
                                InviteRowView(invite: invite, viewModel: viewModel)
                                    .padding(.horizontal, AppTheme.standardPadding)
                            }
                        }
                        .padding(.vertical)
                    }
                    .refreshable {
                        await viewModel.loadInvites()
                    }
                }
            }
            .navigationTitle("Invites")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(AppColors.primaryAccent)
                }
            }
            .onAppear {
                Task {
                    await viewModel.loadInvites()
                }
            }
            .toast($viewModel.toast)
        }
    }
}

struct InviteRowView: View {
    let invite: ListInvite
    @ObservedObject var viewModel: InvitesViewModel
    @State private var isProcessing = false
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            Image(systemName: "doc.text.fill")
                .font(.title2)
                .foregroundColor(AppColors.primaryAccent)
                .frame(width: 40, height: 40)
                .background(AppColors.primaryAccent.opacity(0.1))
                .clipShape(Circle())
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(invite.listName)
                    .font(AppTheme.body.weight(.semibold))
                    .foregroundColor(AppColors.primaryText)
                
                Text("from \(invite.senderName)")
                    .font(AppTheme.caption)
                    .foregroundColor(AppColors.secondaryText)
            }
            
            Spacer()
            
            // Actions
            HStack(spacing: 8) {
                Button(action: {
                    Task {
                        isProcessing = true
                        await viewModel.declineInvite(invite)
                        isProcessing = false
                    }
                }) {
                    Image(systemName: "xmark")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.white)
                        .frame(width: 32, height: 32)
                        .background(Color.red)
                        .clipShape(Circle())
                }
                .disabled(isProcessing)
                
                Button(action: {
                    Task {
                        isProcessing = true
                        await viewModel.acceptInvite(invite)
                        isProcessing = false
                    }
                }) {
                    Image(systemName: "checkmark")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.white)
                        .frame(width: 32, height: 32)
                        .background(AppColors.primaryAccent)
                        .clipShape(Circle())
                }
                .disabled(isProcessing)
            }
        }
        .padding()
        .background(AppColors.groupedBackground)
        .cornerRadius(12)
    }
}

@MainActor
class InvitesViewModel: ObservableObject {
    @Published var invites: [ListInvite] = []
    @Published var toast: Toast?
    
    private let listService = ListService.shared
    private let authService = AuthService.shared
    
    func loadInvites() async {
        guard let userId = authService.currentUser?.id else { return }
        
        do {
            invites = try await listService.getInvitesAsync(for: userId)
        } catch {
            toast = Toast(message: "Failed to load invites: \(error.localizedDescription)", type: .error)
        }
    }
    
    func acceptInvite(_ invite: ListInvite) async {
        guard let userId = authService.currentUser?.id else { return }
        
        do {
            try await listService.acceptInviteAsync(inviteId: invite.id, userId: userId)
            invites.removeAll { $0.id == invite.id }
            toast = Toast(message: "Invite accepted!", type: .success)
        } catch {
            toast = Toast(message: "Failed to accept invite: \(error.localizedDescription)", type: .error)
        }
    }
    
    func declineInvite(_ invite: ListInvite) async {
        guard let userId = authService.currentUser?.id else { return }
        
        do {
            try await listService.declineInviteAsync(inviteId: invite.id, userId: userId)
            invites.removeAll { $0.id == invite.id }
            toast = Toast(message: "Invite declined", type: .info)
        } catch {
            toast = Toast(message: "Failed to decline invite: \(error.localizedDescription)", type: .error)
        }
    }
}

#Preview {
    InvitesView()
}

