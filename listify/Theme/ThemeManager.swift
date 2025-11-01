//
//  ThemeManager.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI
import Combine

class ThemeManager: ObservableObject {
    static let shared = ThemeManager()
    
    @Published var currentTheme: AppThemeOption = .system {
        didSet {
            UserDefaultsManager.shared.save(currentTheme, forKey: Constants.UserDefaultsKeys.selectedTheme)
            objectWillChange.send()
        }
    }
    
    @Published var isDarkMode: Bool = false {
        didSet {
            objectWillChange.send()
        }
    }
    
    private var cancellables = Set<AnyCancellable>()
    
    private init() {
        // Load saved theme
        if let savedTheme = UserDefaultsManager.shared.load(AppThemeOption.self, forKey: Constants.UserDefaultsKeys.selectedTheme) {
            currentTheme = savedTheme
        }
        
        // Observe system dark mode changes
        observeSystemDarkMode()
        updateDarkMode()
    }
    
    private func observeSystemDarkMode() {
        // Observe when app becomes active to catch system changes
        NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)
            .sink { [weak self] _ in
                self?.updateDarkMode()
            }
            .store(in: &cancellables)
    }
    
    func updateDarkMode() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                let userInterfaceStyle = windowScene.traitCollection.userInterfaceStyle
                let newValue = userInterfaceStyle == .dark
                if self.isDarkMode != newValue {
                    self.isDarkMode = newValue
                }
            } else {
                // Fallback to current trait collection
                let traitCollection = UITraitCollection.current
                let userInterfaceStyle = traitCollection.userInterfaceStyle
                let newValue = userInterfaceStyle == .dark
                if self.isDarkMode != newValue {
                    self.isDarkMode = newValue
                }
            }
        }
    }
    
    var effectiveTheme: AppThemeOption {
        if currentTheme == .system {
            return isDarkMode ? .dark : .light
        }
        return currentTheme
    }
    
    var colorScheme: ColorScheme? {
        if currentTheme == .system {
            return nil // Let system decide
        }
        
        switch currentTheme {
        case .dark:
            return .dark
        case .light:
            return .light
        case .blue, .green, .purple, .orange:
            // Custom themes use system preference for base
            return nil
        case .system:
            return nil
        }
    }
    
    func getColors() -> ThemeColors {
        return ThemeColors.colors(for: effectiveTheme, isDarkMode: isDarkMode)
    }
}

