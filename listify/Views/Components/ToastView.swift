//
//  ToastView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

struct Toast: Identifiable {
    let id = UUID()
    let message: String
    let type: ToastType
    var duration: TimeInterval = 3.0
    
    enum ToastType {
        case success
        case error
        case info
        
        var color: Color {
            switch self {
            case .success:
                return Color.green
            case .error:
                return Color.red
            case .info:
                return AppColors.primaryAccent
            }
        }
        
        var icon: String {
            switch self {
            case .success:
                return "checkmark.circle.fill"
            case .error:
                return "xmark.circle.fill"
            case .info:
                return "info.circle.fill"
            }
        }
    }
}

struct ToastView: View {
    let toast: Toast
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: toast.type.icon)
                .foregroundColor(toast.type.color)
                .font(.title3)
            
            Text(toast.message)
                .font(AppTheme.body)
                .foregroundColor(AppColors.primaryText)
            
            Spacer()
        }
        .padding()
        .background(AppColors.groupedBackground)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.2), radius: 8, x: 0, y: 4)
        .padding(.horizontal, 16)
    }
}

struct ToastModifier: ViewModifier {
    @Binding var toast: Toast?
    
    func body(content: Content) -> some View {
        content
            .overlay(
                VStack {
                    if let toast = toast {
                        ToastView(toast: toast)
                            .transition(.move(edge: .top).combined(with: .opacity))
                            .onAppear {
                                DispatchQueue.main.asyncAfter(deadline: .now() + toast.duration) {
                                    withAnimation {
                                        self.toast = nil
                                    }
                                }
                            }
                    }
                    Spacer()
                }
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: toast?.id)
                .zIndex(1000),
                alignment: .top
            )
    }
}

extension View {
    func toast(_ toast: Binding<Toast?>) -> some View {
        modifier(ToastModifier(toast: toast))
    }
}

