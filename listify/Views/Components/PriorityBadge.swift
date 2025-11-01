//
//  PriorityBadge.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

struct PriorityBadge: View {
    let priority: ItemPriority
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: priorityIcon)
                .font(.caption2)
            Text(priority.displayName)
                .font(.caption2.weight(.semibold))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(priorityBackground)
        .foregroundColor(priorityColor)
        .clipShape(Capsule())
    }
    
    private var priorityIcon: String {
        switch priority {
        case .none: return "circle"
        case .low: return "arrow.down"
        case .medium: return "minus"
        case .high: return "arrow.up"
        }
    }
    
    private var priorityColor: Color {
        switch priority {
        case .none: return AppColors.secondaryText
        case .low: return .blue
        case .medium: return .orange
        case .high: return AppColors.error
        }
    }
    
    @ViewBuilder
    private var priorityBackground: some View {
        priorityColor.opacity(0.15)
    }
}

#Preview {
    HStack {
        PriorityBadge(priority: .none)
        PriorityBadge(priority: .low)
        PriorityBadge(priority: .medium)
        PriorityBadge(priority: .high)
    }
    .padding()
    .background(AppColors.background)
}
