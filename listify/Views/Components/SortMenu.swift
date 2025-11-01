//
//  SortMenu.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

struct SortMenu: View {
    @Binding var selectedSort: SortOption
    
    var body: some View {
        Menu {
            ForEach(SortOption.allCases, id: \.self) { option in
                Button(action: {
                    selectedSort = option
                }) {
                    HStack {
                        Text(option.rawValue)
                        if selectedSort == option {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "arrow.up.arrow.down")
                Text("Sort")
            }
            .font(AppTheme.subheadline)
            .foregroundColor(AppColors.primaryAccent)
        }
    }
}

#Preview {
    SortMenu(selectedSort: .constant(.category))
}

