//
//  Category.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import Foundation
import SwiftUI

struct Category: Identifiable, Codable, Hashable {
    let id: String
    var name: String
    var colorHex: String
    
    var color: Color {
        Color(hex: colorHex) ?? .blue
    }
    
    init(id: String = UUID().uuidString, name: String, colorHex: String = "#007AFF") {
        self.id = id
        self.name = name
        self.colorHex = colorHex
    }
    
    static let defaultCategories: [Category] = [
        Category(name: "Produce", colorHex: "#34C759"),
        Category(name: "Meat", colorHex: "#FF3B30"),
        Category(name: "Dairy", colorHex: "#FF9500"),
        Category(name: "Bakery", colorHex: "#FFCC00"),
        Category(name: "Beverages", colorHex: "#007AFF"),
        Category(name: "Snacks", colorHex: "#5856D6"),
        Category(name: "Frozen", colorHex: "#5AC8FA"),
        Category(name: "Other", colorHex: "#8E8E93")
    ]
}

