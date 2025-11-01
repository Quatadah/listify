//
//  Notification.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import Foundation

struct AppNotification: Identifiable, Codable, Hashable {
    let id: String
    var title: String
    var message: String
    var type: NotificationType
    var relatedListId: String?
    var isRead: Bool
    let createdAt: Date
    
    enum NotificationType: String, Codable {
        case listShared = "list_shared"
        case itemAdded = "item_added"
        case itemChecked = "item_checked"
        case inviteReceived = "invite_received"
        case inviteAccepted = "invite_accepted"
    }
    
    init(id: String = UUID().uuidString, title: String, message: String, type: NotificationType, relatedListId: String? = nil, isRead: Bool = false, createdAt: Date = Date()) {
        self.id = id
        self.title = title
        self.message = message
        self.type = type
        self.relatedListId = relatedListId
        self.isRead = isRead
        self.createdAt = createdAt
    }
}

