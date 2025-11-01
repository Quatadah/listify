//
//  ListTemplate.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import Foundation

struct ListTemplate: Identifiable, Codable, Hashable {
    let id: String
    var name: String
    var description: String?
    var icon: String?
    var colorHex: String?
    var userId: String? // nil for default templates
    var isDefault: Bool
    var itemTemplates: [ItemTemplate] // Items associated with this template
    var createdAt: Date
    var updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
        case icon
        case colorHex = "color_hex"
        case userId = "user_id"
        case isDefault = "is_default"
        case itemTemplates = "item_templates"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    init(
        id: String = UUID().uuidString,
        name: String,
        description: String? = nil,
        icon: String? = nil,
        colorHex: String? = nil,
        userId: String? = nil,
        isDefault: Bool = false,
        itemTemplates: [ItemTemplate] = [],
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.icon = icon
        self.colorHex = colorHex
        self.userId = userId
        self.isDefault = isDefault
        self.itemTemplates = itemTemplates
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        description = try container.decodeIfPresent(String.self, forKey: .description)
        icon = try container.decodeIfPresent(String.self, forKey: .icon)
        colorHex = try container.decodeIfPresent(String.self, forKey: .colorHex)
        userId = try container.decodeIfPresent(String.self, forKey: .userId)
        isDefault = try container.decodeIfPresent(Bool.self, forKey: .isDefault) ?? false
        itemTemplates = try container.decodeIfPresent([ItemTemplate].self, forKey: .itemTemplates) ?? []
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
        updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt) ?? Date()
    }
    
    // Convert template to a shopping list
    func toShoppingList(createdBy userId: String) -> ShoppingList {
        let items = itemTemplates.map { template in
            ListItem(
                name: template.name,
                categoryId: template.categoryId,
                isChecked: false,
                addedBy: userId,
                quantity: template.defaultQuantity,
                unit: template.defaultUnit,
                notes: nil,
                priority: .none,
                dueDate: nil,
                price: nil,
                store: nil,
                photoUrl: nil,
                isFavorite: false
            )
        }
        
        return ShoppingList(
            name: name,
            items: items,
            createdBy: userId,
            icon: icon,
            color: colorHex,
            notes: description
        )
    }
}

struct ItemTemplate: Identifiable, Codable, Hashable {
    let id: String
    var name: String
    var categoryId: String?
    var defaultQuantity: Double?
    var defaultUnit: String?
    var userId: String? // nil for default templates
    var isDefault: Bool
    var usageCount: Int
    var createdAt: Date
    var updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case categoryId = "category_id"
        case defaultQuantity = "default_quantity"
        case defaultUnit = "default_unit"
        case userId = "user_id"
        case isDefault = "is_default"
        case usageCount = "usage_count"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    init(
        id: String = UUID().uuidString,
        name: String,
        categoryId: String? = nil,
        defaultQuantity: Double? = nil,
        defaultUnit: String? = nil,
        userId: String? = nil,
        isDefault: Bool = false,
        usageCount: Int = 0,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.categoryId = categoryId
        self.defaultQuantity = defaultQuantity
        self.defaultUnit = defaultUnit
        self.userId = userId
        self.isDefault = isDefault
        self.usageCount = usageCount
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        categoryId = try container.decodeIfPresent(String.self, forKey: .categoryId)
        defaultQuantity = try container.decodeIfPresent(Double.self, forKey: .defaultQuantity)
        defaultUnit = try container.decodeIfPresent(String.self, forKey: .defaultUnit)
        userId = try container.decodeIfPresent(String.self, forKey: .userId)
        isDefault = try container.decodeIfPresent(Bool.self, forKey: .isDefault) ?? false
        usageCount = try container.decodeIfPresent(Int.self, forKey: .usageCount) ?? 0
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
        updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt) ?? Date()
    }
}

extension ListTemplate {
    static var defaultTemplates: [ListTemplate] {
        [
            ListTemplate(
                name: "Weekly Groceries",
                description: "Standard weekly grocery shopping",
                icon: "cart.fill",
                colorHex: "#007AFF",
                isDefault: true,
                itemTemplates: [
                    ItemTemplate(name: "Milk", defaultQuantity: 1, defaultUnit: "L", isDefault: true),
                    ItemTemplate(name: "Bread", defaultQuantity: 1, isDefault: true),
                    ItemTemplate(name: "Eggs", defaultQuantity: 12, isDefault: true),
                    ItemTemplate(name: "Bananas", defaultQuantity: 1, defaultUnit: "kg", isDefault: true)
                ]
            ),
            ListTemplate(
                name: "Party Supplies",
                description: "Everything you need for a party",
                icon: "party.popper.fill",
                colorHex: "#FF9500",
                isDefault: true,
                itemTemplates: [
                    ItemTemplate(name: "Napkins", isDefault: true),
                    ItemTemplate(name: "Plates", isDefault: true),
                    ItemTemplate(name: "Cups", isDefault: true),
                    ItemTemplate(name: "Balloons", isDefault: true)
                ]
            )
        ]
    }
}

