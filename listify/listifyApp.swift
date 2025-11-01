//
//  listifyApp.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI
import Combine

struct TodoItem: Identifiable {
    let id = UUID()
    var title: String
    var isDone: Bool = false
}

@main
struct listifyApp: App {
    @ObservedObject private var authService = AuthService.shared
    @ObservedObject private var themeManager = ThemeManager.shared
    @AppStorage(Constants.UserDefaultsKeys.isOnboardingCompleted) private var isOnboardingCompleted = false
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(themeManager.colorScheme)
                .environmentObject(themeManager)
                .onAppear {
                    // Update dark mode state on app launch
                    themeManager.updateDarkMode()
                }
        }
    }
}

struct ContentView: View {
    @ObservedObject private var authService = AuthService.shared
    @AppStorage(Constants.UserDefaultsKeys.isOnboardingCompleted) private var isOnboardingCompleted = false
    @Environment(\.colorScheme) var colorScheme
    @ObservedObject private var themeManager = ThemeManager.shared
    
    var body: some View {
        Group {
            if !isOnboardingCompleted {
                OnboardingView()
            } else if authService.isAuthenticated {
                MainTabView()
            } else {
                WelcomeView()
            }
        }
        .onChange(of: colorScheme) { newScheme in
            // Sync theme manager with system color scheme changes
            if themeManager.currentTheme == .system {
                themeManager.isDarkMode = newScheme == .dark
            }
        }
        .onAppear {
            // Request notification permissions on app launch
            NotificationService.shared.requestAuthorization()
        }
    }
}
