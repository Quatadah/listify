//
//  CategoryPicker.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

struct CategoryPicker: View {
    @Binding var selectedCategoryId: String?
    let categories: [Category]
    
    private var selectedCategory: Category? {
        guard let selectedCategoryId = selectedCategoryId else { return nil }
        return categories.first { $0.id == selectedCategoryId }
    }
    
    var body: some View {
        Menu {
            // None option
            Button(action: {
                selectedCategoryId = nil
            }) {
                HStack {
                    Text("None")
                    if selectedCategoryId == nil {
                        Image(systemName: "checkmark")
                    }
                }
            }
            
            Divider()
            
            // Category options
            ForEach(categories) { category in
                Button(action: {
                    selectedCategoryId = category.id
                }) {
                    HStack {
                        Circle()
                            .fill(category.color)
                            .frame(width: 12, height: 12)
                        Text(category.name)
                        if selectedCategoryId == category.id {
                            Spacer()
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            HStack {
                if let category = selectedCategory {
                    Circle()
                        .fill(category.color)
                        .frame(width: 12, height: 12)
                    Text(category.name)
                        .foregroundColor(AppColors.primaryText)
                } else {
                    Text("None")
                        .foregroundColor(AppColors.secondaryText)
                }
                Spacer()
                Image(systemName: "chevron.down")
                    .font(.caption2)
                    .foregroundColor(AppColors.secondaryText)
            }
            .padding(12)
            .background(AppColors.groupedBackground)
            .cornerRadius(8)
        }
    }
}

#Preview {
    CategoryPicker(
        selectedCategoryId: .constant(nil),
        categories: Category.defaultCategories
    )
    .padding()
}

