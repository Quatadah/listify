//
//  OnboardingView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI
import Combine

struct OnboardingView: View {
    @State private var currentPage = 0
    @AppStorage(Constants.UserDefaultsKeys.isOnboardingCompleted) private var isOnboardingCompleted = false
    
    let pages = [
        OnboardingPageData(
            iconName: "list.bullet",
            title: "Create & Manage Lists",
            description: "Easily create and organize your shopping lists with a beautiful and intuitive interface."
        ),
        OnboardingPageData(
            iconName: "square.and.arrow.up",
            title: "Share & Collaborate",
            description: "Share your lists with family and friends through QR codes or links. Shop together in real-time."
        ),
        OnboardingPageData(
            iconName: "cart.fill",
            title: "Smart Shopping Experience",
            description: "Categorize items, track progress, and enjoy a seamless shopping experience tailored to you."
        )
    ]
    
    var body: some View {
        ZStack {
            AppColors.background
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(
                            iconName: pages[index].iconName,
                            title: pages[index].title,
                            description: pages[index].description,
                            currentPage: currentPage,
                            totalPages: pages.count
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentPage)
                
                // Navigation buttons
                HStack(spacing: 16) {
                    if currentPage < pages.count - 1 {
                        Button(action: {
                            withAnimation {
                                currentPage += 1
                            }
                        }) {
                            HStack {
                                Text("Next")
                                Image(systemName: "arrow.right")
                            }
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        
                        Button(action: {
                            isOnboardingCompleted = true
                        }) {
                            Text("Skip")
                        }
                        .buttonStyle(TextButtonStyle())
                    } else {
                        Button(action: {
                            isOnboardingCompleted = true
                        }) {
                            Text("Get Started")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    }
                }
                .padding(.horizontal, AppTheme.standardPadding)
                .padding(.bottom, 40)
            }
        }
    }
}

struct OnboardingPageData {
    let iconName: String
    let title: String
    let description: String
}

#Preview {
    OnboardingView()
}

