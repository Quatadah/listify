//
//  ListItem.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import Foundation

enum ItemPriority: String, Codable, CaseIterable {
    case none = "none"
    case low = "low"
    case medium = "medium"
    case high = "high"
    
    var displayName: String {
        switch self {
        case .none: return "None"
        case .low: return "Low"
        case .medium: return "Medium"
        case .high: return "High"
        }
    }
}

struct ListItem: Identifiable, Codable, Hashable {
    let id: String
    var name: String
    var categoryId: String?
    var isChecked: Bool
    var addedBy: String // User ID
    var addedAt: Date
    var checkedAt: Date?
    
    // New enhanced fields
    var quantity: Double?
    var unit: String?
    var notes: String?
    var priority: ItemPriority
    var dueDate: Date?
    var price: Double?
    var store: String?
    var photoUrl: String?
    var isFavorite: Bool
    
    enum CodingKeys: String, CodingKey {
        case id, name, categoryId, isChecked, addedBy, addedAt, checkedAt
        case quantity, unit, notes, priority, dueDate, price, store, photoUrl, isFavorite
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        categoryId = try container.decodeIfPresent(String.self, forKey: .categoryId)
        isChecked = try container.decode(Bool.self, forKey: .isChecked)
        addedBy = try container.decode(String.self, forKey: .addedBy)
        addedAt = try container.decode(Date.self, forKey: .addedAt)
        checkedAt = try container.decodeIfPresent(Date.self, forKey: .checkedAt)
        
        // New fields with defaults for backwards compatibility
        quantity = try container.decodeIfPresent(Double.self, forKey: .quantity)
        unit = try container.decodeIfPresent(String.self, forKey: .unit)
        notes = try container.decodeIfPresent(String.self, forKey: .notes)
        priority = (try? container.decodeIfPresent(ItemPriority.self, forKey: .priority)) ?? .none
        dueDate = try container.decodeIfPresent(Date.self, forKey: .dueDate)
        price = try container.decodeIfPresent(Double.self, forKey: .price)
        store = try container.decodeIfPresent(String.self, forKey: .store)
        photoUrl = try container.decodeIfPresent(String.self, forKey: .photoUrl)
        isFavorite = (try? container.decodeIfPresent(Bool.self, forKey: .isFavorite)) ?? false
    }
    
    init(
        id: String = UUID().uuidString,
        name: String,
        categoryId: String? = nil,
        isChecked: Bool = false,
        addedBy: String,
        addedAt: Date = Date(),
        checkedAt: Date? = nil,
        quantity: Double? = nil,
        unit: String? = nil,
        notes: String? = nil,
        priority: ItemPriority = .none,
        dueDate: Date? = nil,
        price: Double? = nil,
        store: String? = nil,
        photoUrl: String? = nil,
        isFavorite: Bool = false
    ) {
        self.id = id
        self.name = name
        self.categoryId = categoryId
        self.isChecked = isChecked
        self.addedBy = addedBy
        self.addedAt = addedAt
        self.checkedAt = checkedAt
        self.quantity = quantity
        self.unit = unit
        self.notes = notes
        self.priority = priority
        self.dueDate = dueDate
        self.price = price
        self.store = store
        self.photoUrl = photoUrl
        self.isFavorite = isFavorite
    }
}

