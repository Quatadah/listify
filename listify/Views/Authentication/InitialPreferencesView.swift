//
//  InitialPreferencesView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

struct InitialPreferencesView: View {
    @Environment(\.dismiss) var dismiss
    @AppStorage("receiveNotifications") private var receiveNotifications = true
    @State private var showTutorial = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    // Header
                    VStack(spacing: 8) {
                        Text("Almost There!")
                            .font(AppTheme.title1)
                            .padding(.top, 20)
                        
                        Text("Customize your app preferences")
                            .font(AppTheme.subheadline)
                            .foregroundColor(AppColors.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.bottom, 20)
                    
                    // Preferences
                    VStack(spacing: 20) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Notifications")
                                    .font(AppTheme.body)
                                Text("Receive updates on shared lists")
                                    .font(AppTheme.footnote)
                                    .foregroundColor(AppColors.secondaryText)
                            }
                            
                            Spacer()
                            
                            Toggle("", isOn: $receiveNotifications)
                                .tint(AppColors.primaryAccent)
                        }
                        .padding()
                        .background(AppColors.groupedBackground)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, AppTheme.standardPadding)
                    
                    // Tutorial Button
                    Button(action: {
                        showTutorial = true
                    }) {
                        HStack {
                            Image(systemName: "questionmark.circle")
                            Text("View Quick Tutorial")
                        }
                    }
                    .buttonStyle(SecondaryButtonStyle())
                    .padding(.horizontal, AppTheme.standardPadding)
                    
                    Spacer()
                        .frame(height: 20)
                    
                    // Done Button
                    Button(action: {
                        dismiss()
                    }) {
                        Text("Done")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.horizontal, AppTheme.standardPadding)
                }
                .padding(.vertical, 20)
            }
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showTutorial) {
                NavigationStack {
                    VStack(spacing: 20) {
                        Text("Welcome to Listify!")
                            .font(AppTheme.title2)
                            .padding(.top, 40)
                        
                        VStack(alignment: .leading, spacing: 16) {
                            TutorialStep(icon: "list.bullet", title: "Create Lists", description: "Tap the + button to create a new shopping list")
                            TutorialStep(icon: "square.and.arrow.up", title: "Share Lists", description: "Share your lists via QR code or link")
                            TutorialStep(icon: "checkmark.circle", title: "Track Progress", description: "Check off items as you shop")
                        }
                        .padding(.horizontal, AppTheme.standardPadding)
                        
                        Spacer()
                    }
                    .navigationTitle("Tutorial")
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button("Done") {
                                showTutorial = false
                            }
                        }
                    }
                }
            }
        }
    }
}

struct TutorialStep: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(AppColors.primaryAccent)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.body.weight(.semibold))
                Text(description)
                    .font(AppTheme.subheadline)
                    .foregroundColor(AppColors.secondaryText)
            }
        }
    }
}

#Preview {
    InitialPreferencesView()
}

