//
//  Constants.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import Foundation

struct Constants {
    // UserDefaults Keys
    struct UserDefaultsKeys {
        static let isOnboardingCompleted = "isOnboardingCompleted"
        static let currentUserId = "currentUserId"
        static let users = "users"
        static let shoppingLists = "shoppingLists"
        static let categories = "categories"
        static let invites = "invites"
        static let notifications = "notifications"
        static let selectedTheme = "selectedTheme"
    }
    
    // App Info
    static let appName = "Listify"
    static let shareableLinkBase = "listify://join/" // For deep linking
    
    // Default Values
    static let defaultListLimit = 10 // Free tier limit
    
    // Supabase Configuration
    // TODO: Replace with your actual Supabase project URL and anon key
    // Get these from: https://supabase.com/dashboard/project/YOUR_PROJECT/settings/api
    static let supabaseURL = "https://ajzfcjrdsncsewxmqavh.supabase.co" // e.g., "https://xxxxx.supabase.co"
    static let supabaseAnonKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFqemZjanJkc25jc2V3eG1xYXZoIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjE0MDE3MjAsImV4cCI6MjA3Njk3NzcyMH0.vLSb2tAVb2IctImg6HvOR_89YNrXk1ZMaIEC9suE7GY"
    
    // Feature Flags
    static var useSupabase: Bool {
        supabaseURL != "YOUR_SUPABASE_URL" && supabaseAnonKey != "YOUR_SUPABASE_ANON_KEY"
    }
}

