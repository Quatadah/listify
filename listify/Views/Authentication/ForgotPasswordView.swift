//
//  ForgotPasswordView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

struct ForgotPasswordView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = AuthViewModel()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "lock.rotation")
                            .font(.system(size: 60))
                            .foregroundColor(AppColors.primaryAccent)
                            .padding(.top, 40)
                        
                        Text("Reset Password")
                            .font(AppTheme.title1)
                        
                        Text("Enter your email address and we'll send you a link to reset your password")
                            .font(AppTheme.subheadline)
                            .foregroundColor(AppColors.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.bottom, 20)
                    
                    // Email Field
                    TextField("Email", text: $viewModel.email)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                        .padding(.horizontal, AppTheme.standardPadding)
                    
                    // Reset Button
                    Button(action: {
                        Task {
                            await viewModel.resetPassword()
                        }
                    }) {
                        if viewModel.isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                        } else {
                            Text("Reset Password")
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(viewModel.isLoading)
                    .padding(.horizontal, AppTheme.standardPadding)
                    
                    // Back to Login
                    Button(action: {
                        dismiss()
                    }) {
                        Text("Go back to Login")
                    }
                    .buttonStyle(TextButtonStyle())
                }
                .padding(.vertical, 20)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(AppColors.primaryAccent)
                    }
                }
            }
            .alert(viewModel.errorMessage?.hasPrefix("Password reset") ?? false ? "Success" : "Error", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) {
                    viewModel.clearError()
                    if viewModel.errorMessage?.hasPrefix("Password reset") ?? false {
                        dismiss()
                    }
                }
            } message: {
                Text(viewModel.errorMessage ?? "An error occurred")
            }
        }
    }
}

#Preview {
    ForgotPasswordView()
}

