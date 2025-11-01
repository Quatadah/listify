//
//  ProfileSetupView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI
import Combine

struct ProfileSetupView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = AuthViewModel()
    @State private var displayName: String
    @State private var selectedImage: UIImage?
    @State private var showImagePicker = false
    @State private var showInitialPreferences = false
    
    let email: String
    
    init(displayName: String, email: String) {
        _displayName = State(initialValue: displayName)
        self.email = email
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    // Header
                    VStack(spacing: 8) {
                        Text("Complete Your Profile")
                            .font(AppTheme.title1)
                            .padding(.top, 20)
                        
                        Text("Add a few details to personalize your experience")
                            .font(AppTheme.subheadline)
                            .foregroundColor(AppColors.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.bottom, 20)
                    
                    // Profile Picture
                    VStack(spacing: 12) {
                        Button(action: {
                            showImagePicker = true
                        }) {
                            if let image = selectedImage {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                Image(systemName: "person.circle.fill")
                                    .font(.system(size: 100))
                                    .foregroundColor(AppColors.secondaryAccent)
                            }
                        }
                        .frame(width: 120, height: 120)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(AppColors.secondaryAccent, lineWidth: 2)
                        )
                        
                        Button(action: {
                            showImagePicker = true
                        }) {
                            Text("Change Photo")
                                .font(AppTheme.subheadline)
                        }
                        .buttonStyle(TextButtonStyle())
                    }
                    
                    // Display Name
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Display Name")
                            .font(AppTheme.subheadline)
                            .foregroundColor(AppColors.secondaryText)
                        
                        TextField("Display Name", text: $displayName)
                            .textFieldStyle(.roundedBorder)
                            .autocapitalization(.words)
                            .autocorrectionDisabled()
                    }
                    .padding(.horizontal, AppTheme.standardPadding)
                    
                    Spacer()
                        .frame(height: 20)
                    
                    // Proceed Button
                    Button(action: {
                        updateProfile()
                        showInitialPreferences = true
                    }) {
                        Text("Proceed")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(displayName.isEmpty)
                    .padding(.horizontal, AppTheme.standardPadding)
                }
                .padding(.vertical, 20)
            }
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(image: $selectedImage)
            }
            .navigationDestination(isPresented: $showInitialPreferences) {
                InitialPreferencesView()
            }
        }
    }
    
    private func updateProfile() {
        guard var user = viewModel.currentUser else { return }
        user.displayName = displayName
        if let imageData = selectedImage?.jpegData(compressionQuality: 0.8) {
            user.profilePictureData = imageData
        }
        viewModel.updateProfile(user)
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let uiImage = info[.originalImage] as? UIImage {
                parent.image = uiImage
            }
            parent.dismiss()
        }
    }
}

#Preview {
    ProfileSetupView(displayName: "John Doe", email: "john@example.com")
}

