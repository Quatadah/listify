//
//  ItemQuantityView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

struct ItemQuantityView: View {
    @Binding var quantity: Double?
    @Binding var unit: String?
    
    private let units = ["pcs", "kg", "lbs", "oz", "g", "ml", "L", "cup", "tbsp", "tsp"]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Quantity & Unit")
                .font(AppTheme.subheadline)
                .foregroundColor(AppColors.secondaryText)
            
            HStack(spacing: 12) {
                // Quantity field
                VStack(alignment: .leading, spacing: 4) {
                    Text("Quantity")
                        .font(AppTheme.caption)
                        .foregroundColor(AppColors.secondaryText)
                    
                    TextField("0", value: $quantity, format: .number)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(.roundedBorder)
                }
                
                // Unit picker
                VStack(alignment: .leading, spacing: 4) {
                    Text("Unit")
                        .font(AppTheme.caption)
                        .foregroundColor(AppColors.secondaryText)
                    
                    Menu {
                        Button(action: { unit = nil }) {
                            Text("None")
                            if unit == nil {
                                Image(systemName: "checkmark")
                            }
                        }
                        
                        ForEach(units, id: \.self) { unitOption in
                            Button(action: { unit = unitOption }) {
                                Text(unitOption)
                                if unit == unitOption {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    } label: {
                        HStack {
                            Text(unit ?? "None")
                                .foregroundColor(unit == nil ? AppColors.secondaryText : AppColors.primaryText)
                            Spacer()
                            Image(systemName: "chevron.down")
                                .font(.caption2)
                                .foregroundColor(AppColors.secondaryText)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(AppColors.groupedBackground)
                        .cornerRadius(8)
                    }
                }
            }
        }
    }
}

#Preview {
    ItemQuantityView(quantity: .constant(2.5), unit: .constant("kg"))
        .padding()
}
