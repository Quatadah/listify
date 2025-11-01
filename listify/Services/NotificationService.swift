//
//  NotificationService.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import Foundation
import UserNotifications

class NotificationService {
    static let shared = NotificationService()
    
    private init() {}
    
    // MARK: - Permission Request
    
    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("Notification permission granted")
            } else if let error = error {
                print("Notification permission error: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - Item Completion Notification
    
    func notifyItemCompleted(listName: String, itemName: String, completedBy: String, listOwnerId: String) {
        // Only notify if the person who completed it is not the owner
        guard completedBy != listOwnerId else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "Item Completed"
        content.body = "\(itemName) in '\(listName)' has been checked off"
        content.sound = .default
        content.badge = 1
        content.userInfo = [
            "type": "item_completed",
            "listName": listName,
            "itemName": itemName,
            "completedBy": completedBy
        ]
        
        let request = UNNotificationRequest(
            identifier: "item_completed_\(UUID().uuidString)",
            content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 0.1, repeats: false)
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - List Joined Notification
    
    func notifyListJoined(listName: String, joinedBy: String, listOwnerId: String) {
        // Only notify the owner when someone joins
        guard joinedBy != listOwnerId else { return }
        
        // Get the user's name if available
        let userName = getUserName(userId: joinedBy) ?? "Someone"
        
        let content = UNMutableNotificationContent()
        content.title = "New Member Joined"
        content.body = "\(userName) joined your list '\(listName)'"
        content.sound = .default
        content.badge = 1
        content.userInfo = [
            "type": "list_joined",
            "listName": listName,
            "joinedBy": joinedBy
        ]
        
        let request = UNNotificationRequest(
            identifier: "list_joined_\(UUID().uuidString)",
            content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 0.1, repeats: false)
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func getUserName(userId: String) -> String? {
        // Try to get user name from AuthService
        if let user = AuthService.shared.getUser(byId: userId) {
            return user.displayName
        }
        return nil
    }
    
    // MARK: - Badge Management
    
    func updateBadge(count: Int) {
        UNUserNotificationCenter.current().setBadgeCount(count)
    }
    
    func clearBadge() {
        UNUserNotificationCenter.current().setBadgeCount(0)
    }
}

