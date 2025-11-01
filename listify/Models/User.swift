//
//  User.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import Foundation

struct User: Identifiable, Codable, Hashable {
    let id: String
    var displayName: String
    var email: String
    var profilePictureData: Data?
    var createdAt: Date
    
    init(id: String = UUID().uuidString, displayName: String, email: String, profilePictureData: Data? = nil, createdAt: Date = Date()) {
        self.id = id
        self.displayName = displayName
        self.email = email
        self.profilePictureData = profilePictureData
        self.createdAt = createdAt
    }
}

