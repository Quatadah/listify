//
//  UserProfileView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI
import Combine

struct UserProfileView: View {
    @ObservedObject private var authService = AuthService.shared
    @StateObject private var authViewModel = AuthViewModel()
    @State private var displayName: String = ""
    @State private var selectedImage: UIImage?
    @State private var showImagePicker = false
    @State private var showSaveSuccess = false
    
    var body: some View {
        Form {
            Section {
                VStack(spacing: 20) {
                    Button(action: {
                        showImagePicker = true
                    }) {
                        if let image = selectedImage {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                        } else if let profileData = authService.currentUser?.profilePictureData,
                                  let uiImage = UIImage(data: profileData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                        } else {
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 80))
                        }
                    }
                    .frame(width: 100, height: 100)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(AppColors.secondaryAccent, lineWidth: 2)
                    )
                    
                    Text("Tap to change photo")
                        .font(AppTheme.footnote)
                        .foregroundColor(AppColors.secondaryText)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            }
            
            Section("Profile Information") {
                TextField("Display Name", text: $displayName)
            }
            
            Section("Account") {
                HStack {
                    Text("Email")
                        .foregroundColor(AppColors.secondaryText)
                    Spacer()
                    Text(authService.currentUser?.email ?? "")
                        .foregroundColor(AppColors.primaryText)
                }
            }
        }
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save") {
                    saveProfile()
                }
                .disabled(displayName.isEmpty)
            }
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(image: $selectedImage)
        }
        .alert("Profile Updated", isPresented: $showSaveSuccess) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your profile has been updated successfully")
        }
        .onAppear {
            displayName = authService.currentUser?.displayName ?? ""
            if let profileData = authService.currentUser?.profilePictureData,
               let uiImage = UIImage(data: profileData) {
                selectedImage = uiImage
            }
        }
    }
    
    private func saveProfile() {
        guard var user = authService.currentUser else { return }
        user.displayName = displayName
        if let imageData = selectedImage?.jpegData(compressionQuality: 0.8) {
            user.profilePictureData = imageData
        }
        authViewModel.updateProfile(user)
        showSaveSuccess = true
    }
}

#Preview {
    NavigationStack {
        UserProfileView()
    }
}

