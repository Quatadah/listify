//
//  AuthService+Supabase.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import Foundation
import Combine

#if canImport(Supabase)
import Supabase

extension AuthService {
    // MARK: - Supabase Authentication
    
    func signUpWithSupabase(email: String, password: String, displayName: String) async throws -> User {
        let supabase = SupabaseService.shared.client
        
        // Sign up with Supabase Auth
        let authResponse = try await supabase.auth.signUp(
            email: email,
            password: password,
            data: ["display_name": AnyJSON.string(displayName)]
        )
        
        let user = authResponse.user
        
        // Check if email confirmation is required (session might be nil)
        guard authResponse.session != nil else {
            // Email confirmation required
            // The database trigger will automatically create the profile when email is confirmed
            // For now, inform the user to check their email
            throw AuthError.emailConfirmationRequired
        }
        
        // Create user profile
        let userProfile = UserProfile(
            id: user.id,
            displayName: displayName,
            email: email,
            profilePictureUrl: nil,
            createdAt: nil,
            updatedAt: nil
        )
        
        try await supabase
            .from("user_profiles")
            .insert(userProfile)
            .execute()
        
        // Create local User model
        let localUser = User(
            id: user.id.uuidString,
            displayName: displayName,
            email: email,
            profilePictureData: nil,
            createdAt: user.createdAt
        )
        
        await MainActor.run {
            self.currentUser = localUser
            self.isAuthenticated = true
        }
        
        return localUser
    }
    
    func signInWithSupabase(email: String, password: String) async throws -> User {
        let supabase = SupabaseService.shared.client
        
        // Sign in with Supabase Auth
        let session = try await supabase.auth.signIn(
            email: email,
            password: password
        )
        
        let user = session.user
        
        // Fetch user profile
        let profileResponse: [UserProfile] = try await supabase
            .from("user_profiles")
            .select()
            .eq("id", value: user.id)
            .execute()
            .value
        
        // If profile doesn't exist, create it (user is authenticated, so RLS allows it)
        var profile: UserProfile
        if let existingProfile = profileResponse.first {
            profile = existingProfile
        } else {
            // Create profile on the fly
            // Get display name from user metadata if available
            let displayName: String
            let metadata = user.userMetadata
            if case .string(let name) = metadata["display_name"] {
                displayName = name
            } else {
                displayName = user.email ?? "User"
            }
            
            let newProfile = UserProfile(
                id: user.id,
                displayName: displayName,
                email: user.email ?? "",
                profilePictureUrl: nil,
                createdAt: nil,
                updatedAt: nil
            )
            
            try await supabase
                .from("user_profiles")
                .insert(newProfile)
                .execute()
            
            profile = newProfile
        }
        
        // Load profile picture if exists
        var profilePictureData: Data? = nil
        if let urlString = profile.profilePictureUrl,
           let url = URL(string: urlString) {
            let (data, _) = try await URLSession.shared.data(from: url)
            profilePictureData = data
        }
        
        let localUser = User(
            id: user.id.uuidString,
            displayName: profile.displayName,
            email: user.email ?? profile.email,
            profilePictureData: profilePictureData,
            createdAt: user.createdAt
        )
        
        await MainActor.run {
            self.currentUser = localUser
            self.isAuthenticated = true
        }
        
        return localUser
    }
    
    func signOutFromSupabase() async throws {
        let supabase = SupabaseService.shared.client
        try await supabase.auth.signOut()
        
        await MainActor.run {
            self.currentUser = nil
            self.isAuthenticated = false
        }
    }
    
    func resetPasswordWithSupabase(email: String) async throws {
        let supabase = SupabaseService.shared.client
        try await supabase.auth.resetPasswordForEmail(email)
    }
    
    func updateProfileWithSupabase(_ user: User) async throws {
        let supabase = SupabaseService.shared.client
        
        guard let userId = UUID(uuidString: user.id) else {
            throw AuthError.invalidCredentials
        }
        
        // Update profile in database
        let updateData: [String: AnyJSON] = [
            "display_name": AnyJSON.string(user.displayName)
        ]
        
        try await supabase
            .from("user_profiles")
            .update(updateData)
            .eq("id", value: userId)
            .execute()
        
        // If profile picture changed, upload it (you'll need to implement storage)
        // For now, we'll just update the local user
        await MainActor.run {
            self.currentUser = user
        }
    }
    
    func loadCurrentSessionFromSupabase() async {
        let supabase = SupabaseService.shared.client
        
        // Get current session
        let session = try? await supabase.auth.session
        
        guard let session = session,
              let userId = UUID(uuidString: session.user.id.uuidString) else {
            return
        }
        
        // Fetch user profile
        guard let profileResponse: [UserProfile] = try? await supabase
            .from("user_profiles")
            .select()
            .eq("id", value: userId)
            .execute()
            .value,
              let profile = profileResponse.first else {
            return
        }
        
        let localUser = User(
            id: session.user.id.uuidString,
            displayName: profile.displayName,
            email: session.user.email ?? profile.email,
            profilePictureData: nil, // Load separately if needed
            createdAt: session.user.createdAt
        )
        
        await MainActor.run {
            self.currentUser = localUser
            self.isAuthenticated = true
        }
    }
}
#endif

// Database models matching Supabase schema
struct UserProfile: Codable {
    let id: UUID
    let displayName: String
    let email: String
    let profilePictureUrl: String?
    let createdAt: Date?
    let updatedAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case displayName = "display_name"
        case email
        case profilePictureUrl = "profile_picture_url"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

