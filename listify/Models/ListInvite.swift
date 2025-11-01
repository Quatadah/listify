//
//  ListInvite.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import Foundation

struct ListInvite: Identifiable, Codable, Hashable {
    let id: String
    let listId: String
    var listName: String
    let senderId: String
    var senderName: String
    let recipientId: String
    let sentAt: Date
    var status: InviteStatus
    
    enum InviteStatus: String, Codable {
        case pending
        case accepted
        case declined
    }
    
    init(id: String = UUID().uuidString, listId: String, listName: String, senderId: String, senderName: String, recipientId: String, sentAt: Date = Date(), status: InviteStatus = .pending) {
        self.id = id
        self.listId = listId
        self.listName = listName
        self.senderId = senderId
        self.senderName = senderName
        self.recipientId = recipientId
        self.sentAt = sentAt
        self.status = status
    }
}

