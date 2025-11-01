//
//  SettingsView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI
import UIKit
import Combine

struct SettingsView: View {
    @ObservedObject private var authService = AuthService.shared
    @ObservedObject private var themeManager = ThemeManager.shared
    @State private var showUserProfile = false
    @State private var showArchivedLists = false
    @State private var showCategoryManagement = false
    @State private var showHelpFAQ = false
    @State private var showLogoutConfirmation = false
    
    var body: some View {
        NavigationStack {
            List {
                // Account Section
                Section {
                    NavigationLink(destination: UserProfileView()) {
                        HStack {
                            Group {
                                if let profileData = authService.currentUser?.profilePictureData,
                                   let uiImage = UIImage(data: profileData) {
                                    Image(uiImage: uiImage)
                                        .resizable()
                                        .scaledToFill()
                                } else {
                                    Image(systemName: "person.circle.fill")
                                        .font(.title2)
                                }
                            }
                            .frame(width: 40, height: 40)
                            .clipShape(Circle())
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(authService.currentUser?.displayName ?? "User")
                                    .font(AppTheme.body)
                                Text(authService.currentUser?.email ?? "")
                                    .font(AppTheme.footnote)
                                    .foregroundColor(AppColors.secondaryText)
                            }
                        }
                    }
                } header: {
                    Text("Account")
                }
                
                // App Preferences Section
                Section {
                    NavigationLink(destination: ThemeSelectionView()) {
                        HStack {
                            Label("Theme", systemImage: "paintbrush.fill")
                            
                            Spacer()
                            
                            Text(themeManager.currentTheme.displayName)
                                .foregroundColor(AppColors.secondaryText)
                                .font(.subheadline)
                        }
                    }
                    
                    NavigationLink(destination: ArchivedListsView()) {
                        Label("Archived Lists", systemImage: "archivebox")
                    }
                    
                    NavigationLink(destination: CategoryManagementView()) {
                        Label("Categories", systemImage: "tag")
                    }
                    
                    NavigationLink(destination: TemplatesView()) {
                        Label("Templates", systemImage: "doc.on.doc.fill")
                    }
                } header: {
                    Text("App Preferences")
                }
                
                // Support Section
                Section {
                    NavigationLink(destination: HelpFAQView()) {
                        Label("Help & FAQ", systemImage: "questionmark.circle")
                    }
                } header: {
                    Text("Support")
                }
                
                // Sign Out Section
                Section {
                    Button(role: .destructive, action: {
                        showLogoutConfirmation = true
                    }) {
                        HStack {
                            Spacer()
                            Text("Sign Out")
                                .foregroundColor(AppColors.error)
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Settings")
            .confirmationDialog("Sign Out", isPresented: $showLogoutConfirmation, titleVisibility: .visible) {
                Button("Sign Out", role: .destructive) {
                    authService.signOut()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Are you sure you want to sign out?")
            }
        }
    }
}

#Preview {
    SettingsView()
}

