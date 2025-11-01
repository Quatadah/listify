//
//  LoginView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

struct LoginView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = AuthViewModel()
    @State private var showForgotPassword = false
    @State private var showSignUp = false
    @State private var showProfileSetup = false
    @State private var socialSignUpEmail = ""
    @State private var socialSignUpDisplayName = ""
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("Welcome Back")
                            .font(AppTheme.title1)
                            .padding(.top, 20)
                        
                        Text("Sign in to continue")
                            .font(AppTheme.subheadline)
                            .foregroundColor(AppColors.secondaryText)
                    }
                    .padding(.bottom, 20)
                    
                    // Form
                    VStack(spacing: 20) {
                        TextField("Email", text: $viewModel.email)
                            .textFieldStyle(.roundedBorder)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                            .autocorrectionDisabled()
                        
                        SecureField("Password", text: $viewModel.password)
                            .textFieldStyle(.roundedBorder)
                    }
                    .padding(.horizontal, AppTheme.standardPadding)
                    
                    // Forgot Password
                    HStack {
                        Spacer()
                        Button(action: {
                            showForgotPassword = true
                        }) {
                            Text("Forgot Password?")
                        }
                        .buttonStyle(TextButtonStyle())
                    }
                    .padding(.horizontal, AppTheme.standardPadding)
                    
                    // Login Button
                    Button(action: {
                        Task {
                            await viewModel.signIn()
                            if viewModel.isAuthenticated {
                                dismiss()
                            }
                        }
                    }) {
                        if viewModel.isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                        } else {
                            Text("Log In")
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(viewModel.isLoading)
                    .padding(.horizontal, AppTheme.standardPadding)
                    
                    // Social Sign In
                    VStack(spacing: 12) {
                        HStack {
                            Rectangle()
                                .fill(AppColors.secondaryAccent)
                                .frame(height: 1)
                            
                            Text("or")
                                .font(AppTheme.subheadline)
                                .foregroundColor(AppColors.secondaryText)
                            
                            Rectangle()
                                .fill(AppColors.secondaryAccent)
                                .frame(height: 1)
                        }
                        .padding(.horizontal, AppTheme.standardPadding)
                        
                        // Apple Sign In Button (Mock)
                        Button(action: {
                            Task {
                                socialSignUpEmail = "user\(Int.random(in: 1000...9999))@apple.com"
                                socialSignUpDisplayName = "Apple User"
                                await viewModel.signInWithApple(displayName: socialSignUpDisplayName, email: socialSignUpEmail)
                                if viewModel.isAuthenticated {
                                    showProfileSetup = true
                                }
                            }
                        }) {
                            HStack {
                                Image(systemName: "applelogo")
                                Text("Continue with Apple")
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.black)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }
                        .disabled(viewModel.isLoading)
                        .padding(.horizontal, AppTheme.standardPadding)
                        
                        // Google Sign In Button (Mock)
                        Button(action: {
                            Task {
                                socialSignUpEmail = "user\(Int.random(in: 1000...9999))@gmail.com"
                                socialSignUpDisplayName = "Google User"
                                await viewModel.signInWithGoogle(displayName: socialSignUpDisplayName, email: socialSignUpEmail)
                                if viewModel.isAuthenticated {
                                    showProfileSetup = true
                                }
                            }
                        }) {
                            HStack {
                                Image(systemName: "globe")
                                Text("Continue with Google")
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(AppColors.secondaryAccent, lineWidth: 1)
                            )
                            .foregroundColor(AppColors.primaryText)
                        }
                        .disabled(viewModel.isLoading)
                        .padding(.horizontal, AppTheme.standardPadding)
                    }
                    
                    // Sign Up Link
                    HStack {
                        Text("Don't have an account?")
                            .font(AppTheme.subheadline)
                            .foregroundColor(AppColors.secondaryText)
                        
                        Button(action: {
                            showSignUp = true
                        }) {
                            Text("Sign Up")
                        }
                        .buttonStyle(TextButtonStyle())
                    }
                    .padding(.top, 8)
                }
                .padding(.vertical, 20)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(AppColors.secondaryText)
                    }
                }
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) {
                    viewModel.clearError()
                }
            } message: {
                Text(viewModel.errorMessage ?? "An error occurred")
            }
            .navigationDestination(isPresented: $showForgotPassword) {
                ForgotPasswordView()
            }
            .navigationDestination(isPresented: $showSignUp) {
                SignUpView()
            }
            .navigationDestination(isPresented: $showProfileSetup) {
                ProfileSetupView(displayName: socialSignUpDisplayName, email: socialSignUpEmail)
            }
        }
    }
}

#Preview {
    LoginView()
}

