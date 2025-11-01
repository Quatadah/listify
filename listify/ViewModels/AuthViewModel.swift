//
//  AuthViewModel.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class AuthViewModel: ObservableObject {
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var displayName: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var showError: Bool = false
    
    private let authService = AuthService.shared
    
    var isAuthenticated: Bool {
        authService.isAuthenticated
    }
    
    var currentUser: User? {
        authService.currentUser
    }
    
    init() {
        // Observe auth state changes
    }
    
    func signUp() async {
        isLoading = true
        errorMessage = nil
        showError = false
        
        guard !email.isEmpty, !password.isEmpty, !displayName.isEmpty else {
            errorMessage = "Please fill in all fields."
            showError = true
            isLoading = false
            return
        }
        
        guard password.count >= 6 else {
            errorMessage = "Password must be at least 6 characters."
            showError = true
            isLoading = false
            return
        }
        
        do {
            _ = try await authService.signUp(email: email, password: password, displayName: displayName)
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
        
        isLoading = false
    }
    
    func signIn() async {
        isLoading = true
        errorMessage = nil
        showError = false
        
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please fill in all fields."
            showError = true
            isLoading = false
            return
        }
        
        do {
            _ = try await authService.signIn(email: email, password: password)
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
        
        isLoading = false
    }
    
    func resetPassword() async {
        isLoading = true
        errorMessage = nil
        showError = false
        
        guard !email.isEmpty else {
            errorMessage = "Please enter your email."
            showError = true
            isLoading = false
            return
        }
        
        do {
            try await authService.resetPassword(email: email)
            errorMessage = "Password reset link sent to your email."
            showError = true
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
        
        isLoading = false
    }
    
    func signInWithApple(displayName: String, email: String) async {
        isLoading = true
        errorMessage = nil
        showError = false
        
        do {
            _ = try await authService.signInWithApple(displayName: displayName, email: email)
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
        
        isLoading = false
    }
    
    func signInWithGoogle(displayName: String, email: String) async {
        isLoading = true
        errorMessage = nil
        showError = false
        
        do {
            _ = try await authService.signInWithGoogle(displayName: displayName, email: email)
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
        
        isLoading = false
    }
    
    func signOut() {
        authService.signOut()
    }
    
    func updateProfile(_ user: User) {
        authService.updateUser(user)
    }
    
    func clearError() {
        errorMessage = nil
        showError = false
    }
}

