//
//  OnboardingPageView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

struct OnboardingPageView: View {
    let iconName: String
    let title: String
    let description: String
    let currentPage: Int
    let totalPages: Int
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Icon
            Image(systemName: iconName)
                .font(.system(size: 80))
                .foregroundColor(AppColors.primaryAccent)
                .padding(.bottom, 20)
            
            // Title
            Text(title)
                .font(AppTheme.title1)
                .multilineTextAlignment(.center)
                .padding(.horizontal, AppTheme.standardPadding)
            
            // Description
            Text(description)
                .font(AppTheme.body)
                .foregroundColor(AppColors.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, AppTheme.standardPadding * 2)
            
            Spacer()
            
            // Page indicators
            HStack(spacing: 8) {
                ForEach(0..<totalPages, id: \.self) { index in
                    Circle()
                        .fill(index == currentPage ? AppColors.primaryAccent : AppColors.secondaryAccent)
                        .frame(width: 8, height: 8)
                }
            }
            .padding(.bottom, 40)
        }
    }
}

#Preview {
    OnboardingPageView(
        iconName: "list.bullet",
        title: "Create & Manage Lists",
        description: "Easily create and organize your shopping lists",
        currentPage: 0,
        totalPages: 3
    )
}

