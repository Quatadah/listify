//
//  WelcomeView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

struct WelcomeView: View {
    @State private var showSignUp = false
    @State private var showLogin = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 40) {
                Spacer()
                
                // App Logo/Title
                VStack(spacing: 16) {
                    Image(systemName: "cart.fill")
                        .font(.system(size: 80))
                        .foregroundColor(AppColors.primaryAccent)
                    
                    Text(Constants.appName)
                        .font(AppTheme.largeTitle)
                        .foregroundColor(AppColors.primaryText)
                    
                    Text("Your smart shopping companion")
                        .font(AppTheme.subheadline)
                        .foregroundColor(AppColors.secondaryText)
                }
                .padding(.bottom, 40)
                
                Spacer()
                
                // Action Buttons
                VStack(spacing: 16) {
                    Button(action: {
                        showSignUp = true
                    }) {
                        Text("Sign Up")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    
                    Button(action: {
                        showLogin = true
                    }) {
                        Text("Log In")
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }
                .padding(.horizontal, AppTheme.standardPadding)
                .padding(.bottom, 40)
            }
            .navigationDestination(isPresented: $showSignUp) {
                SignUpView()
            }
            .navigationDestination(isPresented: $showLogin) {
                LoginView()
            }
        }
    }
}

#Preview {
    WelcomeView()
}

