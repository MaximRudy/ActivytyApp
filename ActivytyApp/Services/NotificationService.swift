import Foundation
import UserNotifications

@MainActor
final class NotificationService: ObservableObject {
    
    @Published private(set) var isAuthorized = false
    @Published private(set) var notificationError: String?
    
    private let notificationCenter = UNUserNotificationCenter.current()
    
    init() {
        Task {
            await requestNotificationPermission()
        }
    }
    
    func requestNotificationPermission() async {
        do {
            let granted = try await notificationCenter.requestAuthorization(options: [.alert, .sound, .badge])
            isAuthorized = granted
            
            if !granted {
                notificationError = "Notification permission denied. Enable in Settings."
            }
            
            print(granted ? "Notification permission granted" : "Notification permission denied")
        } catch {
            print("Notification permission error: \(error)")
            notificationError = "Failed to request notification permission: \(error.localizedDescription)"
            isAuthorized = false
        }
    }
    
    func sendSessionNotification(minute: Int, activityName: String) {
        guard isAuthorized else {
            print("Cannot send notification - not authorized")
            return
        }
        
        let content = UNMutableNotificationContent()
        content.title = "Usage Time Alert"
        content.body = "You've been using \(activityName) for \(minute) minute\(minute == 1 ? "" : "s")"
        content.sound = .default
        content.categoryIdentifier = "SESSION_ALERT"
        
        let request = UNNotificationRequest(
            identifier: "session-\(minute)-\(activityName)-\(Date().timeIntervalSince1970)",
            content: content,
            trigger: nil
        )
        
        notificationCenter.add(request) { error in
            if let error = error {
                print("Failed to send session notification: \(error)")
            } else {
                print("Sent session notification for \(activityName) - \(minute)min")
            }
        }
    }
    
    func sendBlockNotification(activityName: String) {
        guard isAuthorized else {
            print("Cannot send notification - not authorized")
            return
        }
        
        let content = UNMutableNotificationContent()
        content.title = "Activity Blocked"
        content.body = "\(activityName) is blocked for 1 minute. Take a break!"
        content.sound = .default
        content.categoryIdentifier = "BLOCK_ALERT"
        
        let request = UNNotificationRequest(
            identifier: "block-\(activityName)-\(Date().timeIntervalSince1970)",
            content: content,
            trigger: nil
        )
        
        notificationCenter.add(request) { error in
            if let error = error {
                print("Failed to send block notification: \(error)")
            } else {
                print("Sent block notification for \(activityName)")
            }
        }
    }
    
    func sendUnblockNotification(activityName: String) {
        guard isAuthorized else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "Activity Unblocked"
        content.body = "\(activityName) is now available. Your session timer has been reset."
        content.sound = .default
        content.categoryIdentifier = "UNBLOCK_ALERT"
        
        let request = UNNotificationRequest(
            identifier: "unblock-\(activityName)-\(Date().timeIntervalSince1970)",
            content: content,
            trigger: nil
        )
        
        notificationCenter.add(request) { error in
            if let error = error {
                print("Failed to send unblock notification: \(error)")
            } else {
                print("Sent unblock notification for \(activityName)")
            }
        }
    }
    
    func removeAllDeliveredNotifications() {
        notificationCenter.removeAllDeliveredNotifications()
        print("Removed all delivered notifications")
    }
    
    func removePendingNotifications(for activityName: String) {
        notificationCenter.getPendingNotificationRequests { requests in
            let identifiersToRemove = requests
                .filter { $0.identifier.contains(activityName) }
                .map { $0.identifier }
            
            self.notificationCenter.removePendingNotificationRequests(withIdentifiers: identifiersToRemove)
            print("Removed \(identifiersToRemove.count) pending notifications for \(activityName)")
        }
    }
}
