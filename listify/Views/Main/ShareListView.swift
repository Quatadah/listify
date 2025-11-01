//
//  ShareListView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct ShareListView: View {
    @Environment(\.dismiss) var dismiss
    let list: ShoppingList
    @StateObject private var viewModel = ShareListViewModel()
    @State private var shareLink: String = ""
    @State private var inviteEmail = ""
    @State private var showInviteSection = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    // Header
                    VStack(spacing: 8) {
                        Text("Share List")
                            .font(AppTheme.title1)
                        
                        Text(list.name)
                            .font(AppTheme.subheadline)
                            .foregroundColor(AppColors.secondaryText)
                    }
                    .padding(.top, 20)
                    
                    // QR Code
                    #if canImport(UIKit)
                    if let qrImage = QRCodeService.shared.generateQRCode(for: list.shareCode) {
                        Image(uiImage: qrImage)
                            .resizable()
                            .interpolation(.none)
                            .scaledToFit()
                            .frame(width: 250, height: 250)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                    }
                    #endif
                    
                    // Share Link
                    VStack(spacing: 12) {
                        Text("Shareable Link")
                            .font(AppTheme.subheadline)
                            .foregroundColor(AppColors.secondaryText)
                        
                        Text(shareLink.isEmpty ? "Generating..." : shareLink)
                            .font(AppTheme.body)
                            .foregroundColor(AppColors.primaryText)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(AppColors.groupedBackground)
                            .cornerRadius(10)
                            .textSelection(.enabled)
                        
                        Button(action: {
    #if canImport(UIKit)
        UIPasteboard.general.string = shareLink
    #else
        // No-op on platforms without UIKit
    #endif
                        }) {
                            HStack {
                                Image(systemName: "doc.on.doc")
                                Text("Copy Link")
                            }
                        }
                        .buttonStyle(SecondaryButtonStyle())
                    }
                    .padding(.horizontal, AppTheme.standardPadding)
                    
                    // Invite by Email Section
                    VStack(alignment: .leading, spacing: 12) {
                        Button(action: {
                            showInviteSection.toggle()
                        }) {
                            HStack {
                                Image(systemName: showInviteSection ? "chevron.down" : "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(AppColors.secondaryText)
                                Text("Invite by Email")
                                    .font(AppTheme.subheadline.weight(.semibold))
                                    .foregroundColor(AppColors.primaryText)
                                Spacer()
                            }
                        }
                        
                        if showInviteSection {
                            VStack(spacing: 12) {
                                TextField("Enter email address", text: $inviteEmail)
                                    .textFieldStyle(.roundedBorder)
                                    .keyboardType(.emailAddress)
                                    .autocapitalization(.none)
                                    .autocorrectionDisabled()
                                
                                Button(action: {
                                    Task {
                                        await viewModel.sendInvite(listId: list.id, recipientEmail: inviteEmail)
                                        if viewModel.toast?.type == .success {
                                            inviteEmail = ""
                                        }
                                    }
                                }) {
                                    HStack {
                                        if viewModel.isSending {
                                            ProgressView()
                                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        } else {
                                            Image(systemName: "paperplane.fill")
                                            Text("Send Invite")
                                        }
                                    }
                                }
                                .buttonStyle(PrimaryButtonStyle())
                                .disabled(inviteEmail.isEmpty || viewModel.isSending || !inviteEmail.contains("@"))
                            }
                            .padding(.top, 8)
                        }
                    }
                    .padding()
                    .background(AppColors.groupedBackground)
                    .cornerRadius(12)
                    .padding(.horizontal, AppTheme.standardPadding)
                    
                    // Instructions
                    VStack(alignment: .leading, spacing: 8) {
                        Text("How to share:")
                            .font(.subheadline.weight(.semibold))
                        
                        VStack(alignment: .leading, spacing: 4) {
                            InstructionStep(number: "1", text: "Show the QR code to others to scan")
                            InstructionStep(number: "2", text: "Or share the link via message, email, etc.")
                            InstructionStep(number: "3", text: "Or invite users by email")
                            InstructionStep(number: "4", text: "They can join your list instantly")
                        }
                    }
                    .padding()
                    .background(AppColors.groupedBackground)
                    .cornerRadius(12)
                    .padding(.horizontal, AppTheme.standardPadding)
                }
                .padding(.vertical, 20)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(AppColors.primaryAccent)
                }
            }
            .onAppear {
                shareLink = "\(Constants.shareableLinkBase)\(list.shareCode)"
            }
            .toast($viewModel.toast)
        }
    }
}

@MainActor
class ShareListViewModel: ObservableObject {
    @Published var toast: Toast?
    @Published var isSending = false
    
    private let listService = ListService.shared
    private let authService = AuthService.shared
    
    func sendInvite(listId: String, recipientEmail: String) async {
        guard let senderId = authService.currentUser?.id else {
            toast = Toast(message: "Please sign in to send invites", type: .error)
            return
        }
        
        // Find user by email
        let recipientId = await findUserByEmail(recipientEmail)
        guard let recipientId = recipientId else {
            toast = Toast(message: "User not found. They need to sign up first.", type: .error)
            return
        }
        
        isSending = true
        
        do {
            try await listService.sendInviteAsync(listId: listId, recipientId: recipientId, senderId: senderId)
            toast = Toast(message: "Invite sent successfully!", type: .success)
            NotificationService.shared.notifyListJoined(
                listName: "",
                joinedBy: recipientId,
                listOwnerId: senderId
            )
        } catch {
            toast = Toast(message: "Failed to send invite: \(error.localizedDescription)", type: .error)
        }
        
        isSending = false
    }
    
    private func findUserByEmail(_ email: String) async -> String? {
        #if canImport(Supabase)
        if Constants.useSupabase {
            // Query Supabase for user by email
            let supabase = SupabaseService.shared.client
            do {
                // Query user_profiles table for matching email
                struct UserProfileDB: Codable {
                    let id: UUID
                    let email: String
                }
                
                let response: [UserProfileDB] = try await supabase
                    .from("user_profiles")
                    .select("id, email")
                    .eq("email", value: email)
                    .execute()
                    .value
                
                return response.first?.id.uuidString
            } catch {
                print("Error finding user: \(error)")
                return nil
            }
        }
        #endif
        
        // Local fallback - search in stored users
        let storage = UserDefaultsManager.shared
        let users = storage.loadArray(User.self, forKey: Constants.UserDefaultsKeys.users)
        return users.first(where: { $0.email.lowercased() == email.lowercased() })?.id
    }
}

struct InstructionStep: View {
    let number: String
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(number)
                .font(.caption.weight(.bold))
                .foregroundColor(.white)
                .frame(width: 20, height: 20)
                .background(AppColors.primaryAccent)
                .clipShape(Circle())
            
            Text(text)
                .font(AppTheme.subheadline)
                .foregroundColor(AppColors.primaryText)
            
            Spacer()
        }
    }
}

#Preview {
    ShareListView(list: ShoppingList(name: "Test List", createdBy: "user1", shareCode: "DEMO-CODE"))
}

