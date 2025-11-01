//
//  MainTabView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI
import Combine

struct MainTabView: View {
    @ObservedObject private var authService = AuthService.shared
    @ObservedObject private var listService = ListService.shared
    
    var body: some View {
        TabView {
            MyListsView()
                .tabItem {
                    Label("My Lists", systemImage: "list.bullet")
                }
            
            SharedListsView()
                .tabItem {
                    Label("Shared", systemImage: "person.2")
                }
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
        }
        .accentColor(AppColors.primaryAccent)
        .onAppear {
            // Refresh lists from Supabase when tab view appears
            if authService.isAuthenticated {
                Task {
                    await listService.refreshLists()
                }
            }
        }
    }
}

#Preview {
    MainTabView()
}

