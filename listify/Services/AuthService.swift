//
//  AuthService.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import Foundation
import Combine

class AuthService: ObservableObject {
    static let shared = AuthService()
    
    @Published var currentUser: User?
    @Published var isAuthenticated: Bool = false
    
    private let storage = UserDefaultsManager.shared
    
    private init() {
        loadCurrentUser()
    }
    
    // MARK: - Authentication
    
    func signUp(email: String, password: String, displayName: String) async throws -> User {
        // Use Supabase if configured, otherwise use mock
        #if canImport(Supabase)
        if Constants.useSupabase {
            return try await signUpWithSupabase(email: email, password: password, displayName: displayName)
        }
        #endif
        
        // Mock implementation
        var users = storage.loadArray(User.self, forKey: Constants.UserDefaultsKeys.users)
        if users.contains(where: { $0.email == email }) {
            throw AuthError.emailAlreadyExists
        }
        
        // Create new user
        let user = User(displayName: displayName, email: email)
        users.append(user)
        storage.saveArray(users, forKey: Constants.UserDefaultsKeys.users)
        
        // Set as current user
        await MainActor.run {
            self.currentUser = user
            self.isAuthenticated = true
            storage.set(user.id, forKey: Constants.UserDefaultsKeys.currentUserId)
        }
        
        return user
    }
    
    func signIn(email: String, password: String) async throws -> User {
        // Use Supabase if configured, otherwise use mock
        #if canImport(Supabase)
        if Constants.useSupabase {
            return try await signInWithSupabase(email: email, password: password)
        }
        #endif
        
        // Mock implementation
        let users = storage.loadArray(User.self, forKey: Constants.UserDefaultsKeys.users)
        guard let user = users.first(where: { $0.email == email }) else {
            throw AuthError.userNotFound
        }
        
        await MainActor.run {
            self.currentUser = user
            self.isAuthenticated = true
            storage.set(user.id, forKey: Constants.UserDefaultsKeys.currentUserId)
        }
        
        return user
    }
    
    func signOut() {
        Task {
            #if canImport(Supabase)
            if Constants.useSupabase {
                try? await signOutFromSupabase()
                return
            }
            #endif
            
            await MainActor.run {
                self.currentUser = nil
                self.isAuthenticated = false
                self.storage.remove(forKey: Constants.UserDefaultsKeys.currentUserId)
            }
        }
    }
    
    func updateUser(_ user: User) {
        var users = storage.loadArray(User.self, forKey: Constants.UserDefaultsKeys.users)
        if let index = users.firstIndex(where: { $0.id == user.id }) {
            users[index] = user
            storage.saveArray(users, forKey: Constants.UserDefaultsKeys.users)
            
            if currentUser?.id == user.id {
                currentUser = user
            }
        }
    }
    
    func resetPassword(email: String) async throws {
        #if canImport(Supabase)
        if Constants.useSupabase {
            try await resetPasswordWithSupabase(email: email)
            return
        }
        #endif
        
        // Mock implementation
        let users = storage.loadArray(User.self, forKey: Constants.UserDefaultsKeys.users)
        guard users.contains(where: { $0.email == email }) else {
            throw AuthError.userNotFound
        }
        // Mock: In real app, this would send reset email
    }
    
    // MARK: - Social Login (Mock)
    
    func signInWithApple(displayName: String, email: String) async throws -> User {
        var users = storage.loadArray(User.self, forKey: Constants.UserDefaultsKeys.users)
        
        // Check if user exists
        if let existingUser = users.first(where: { $0.email == email }) {
            await MainActor.run {
                self.currentUser = existingUser
                self.isAuthenticated = true
                storage.set(existingUser.id, forKey: Constants.UserDefaultsKeys.currentUserId)
            }
            return existingUser
        }
        
        // Create new user
        let user = User(displayName: displayName, email: email)
        users.append(user)
        storage.saveArray(users, forKey: Constants.UserDefaultsKeys.users)
        
        await MainActor.run {
            self.currentUser = user
            self.isAuthenticated = true
            storage.set(user.id, forKey: Constants.UserDefaultsKeys.currentUserId)
        }
        
        return user
    }
    
    func signInWithGoogle(displayName: String, email: String) async throws -> User {
        // Same logic as Apple Sign In
        return try await signInWithApple(displayName: displayName, email: email)
    }
    
    // MARK: - User Lookup
    
    func getUser(byId userId: String) -> User? {
        #if canImport(Supabase)
        if Constants.useSupabase {
            // Try to get from cache or current user
            if let current = currentUser, current.id == userId {
                return current
            }
            // For now, return nil if not found. In a full implementation, you'd query the database
            return nil
        }
        #endif
        
        // Mock implementation
        let users = storage.loadArray(User.self, forKey: Constants.UserDefaultsKeys.users)
        return users.first { $0.id == userId }
    }
    
    // MARK: - Private Helpers
    
    private func loadCurrentUser() {
        Task {
            #if canImport(Supabase)
            if Constants.useSupabase {
                await loadCurrentSessionFromSupabase()
                return
            }
            #endif
                // Mock implementation
                guard let userId = storage.string(forKey: Constants.UserDefaultsKeys.currentUserId) else {
                    return
                }
                
                let users = storage.loadArray(User.self, forKey: Constants.UserDefaultsKeys.users)
                if let user = users.first(where: { $0.id == userId }) {
                    await MainActor.run {
                        currentUser = user
                        isAuthenticated = true
                    }
                }
            }
        }
    }


enum AuthError: LocalizedError {
    case emailAlreadyExists
    case userNotFound
    case invalidCredentials
    case weakPassword
    case emailConfirmationRequired
    
    var errorDescription: String? {
        switch self {
        case .emailAlreadyExists:
            return "An account with this email already exists."
        case .userNotFound:
            return "No account found with this email."
        case .invalidCredentials:
            return "Invalid email or password."
        case .weakPassword:
            return "Password must be at least 6 characters."
        case .emailConfirmationRequired:
            return "Please check your email to confirm your account before signing in."
        }
    }
}

