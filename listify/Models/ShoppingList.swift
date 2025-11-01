//
//  ShoppingList.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import Foundation

struct ShoppingList: Identifiable, Codable, Hashable {
    let id: String
    var name: String
    var items: [ListItem]
    var createdBy: String // User ID
    var sharedWith: [String] // User IDs
    var createdAt: Date
    var updatedAt: Date
    var isArchived: Bool
    var shareCode: String // For QR code sharing
    
    // New enhanced fields
    var icon: String?
    var color: String?
    var dueDate: Date?
    var budget: Double?
    var location: String?
    var notes: String?
    var isFavorite: Bool
    var reminderEnabled: Bool
    var reminderDate: Date?
    
    enum CodingKeys: String, CodingKey {
        case id, name, items, createdBy, sharedWith, createdAt, updatedAt, isArchived, shareCode
        case icon, color, dueDate, budget, location, notes, isFavorite, reminderEnabled, reminderDate
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        items = try container.decode([ListItem].self, forKey: .items)
        createdBy = try container.decode(String.self, forKey: .createdBy)
        sharedWith = try container.decode([String].self, forKey: .sharedWith)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
        isArchived = try container.decode(Bool.self, forKey: .isArchived)
        shareCode = try container.decode(String.self, forKey: .shareCode)
        
        // New fields with defaults for backwards compatibility
        icon = try container.decodeIfPresent(String.self, forKey: .icon)
        color = try container.decodeIfPresent(String.self, forKey: .color)
        dueDate = try container.decodeIfPresent(Date.self, forKey: .dueDate)
        budget = try container.decodeIfPresent(Double.self, forKey: .budget)
        location = try container.decodeIfPresent(String.self, forKey: .location)
        notes = try container.decodeIfPresent(String.self, forKey: .notes)
        isFavorite = (try? container.decodeIfPresent(Bool.self, forKey: .isFavorite)) ?? false
        reminderEnabled = (try? container.decodeIfPresent(Bool.self, forKey: .reminderEnabled)) ?? false
        reminderDate = try container.decodeIfPresent(Date.self, forKey: .reminderDate)
    }
    
    var completedItemsCount: Int {
        items.filter { $0.isChecked }.count
    }
    
    var totalItemsCount: Int {
        items.count
    }
    
    var progressPercentage: Double {
        guard totalItemsCount > 0 else { return 0 }
        return Double(completedItemsCount) / Double(totalItemsCount)
    }
    
    var totalPrice: Double {
        items.compactMap { $0.price }.reduce(0, +)
    }
    
    init(
        id: String = UUID().uuidString,
        name: String,
        items: [ListItem] = [],
        createdBy: String,
        sharedWith: [String] = [],
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        isArchived: Bool = false,
        shareCode: String = "",
        icon: String? = nil,
        color: String? = nil,
        dueDate: Date? = nil,
        budget: Double? = nil,
        location: String? = nil,
        notes: String? = nil,
        isFavorite: Bool = false,
        reminderEnabled: Bool = false,
        reminderDate: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.items = items
        self.createdBy = createdBy
        self.sharedWith = sharedWith
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.isArchived = isArchived
        self.shareCode = shareCode.isEmpty ? UUID().uuidString : shareCode
        self.icon = icon
        self.color = color
        self.dueDate = dueDate
        self.budget = budget
        self.location = location
        self.notes = notes
        self.isFavorite = isFavorite
        self.reminderEnabled = reminderEnabled
        self.reminderDate = reminderDate
    }
}

