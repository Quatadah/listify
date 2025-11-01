//
//  SupabaseService.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import Foundation

#if canImport(Supabase)
import Supabase
#endif

class SupabaseService {
    static let shared = SupabaseService()
    
    #if canImport(Supabase)
    let client: SupabaseClient
    
    private init() {
        guard Constants.useSupabase,
              let supabaseURL = URL(string: Constants.supabaseURL),
              !Constants.supabaseAnonKey.isEmpty else {
            // Fallback - this should never be used if Supabase isn't configured
            // But we need to initialize it, so use dummy values
            self.client = SupabaseClient(
                supabaseURL: URL(string: "https://placeholder.supabase.co")!,
                supabaseKey: "placeholder"
            )
            return
        }
        
        self.client = SupabaseClient(supabaseURL: supabaseURL, supabaseKey: Constants.supabaseAnonKey)
    }
    #else
    // Placeholder for when Supabase package isn't added yet
    private init() {}
    #endif
}

