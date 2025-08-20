import Foundation

struct ActivitySession: Identifiable {
    let id = UUID()
    let activity: Activity
    let startTime: Date
    private(set) var isActive: Bool
    private(set) var duration: TimeInterval
    private(set) var lastNotificationMinute: Int
    private(set) var isBlocked: Bool
    private(set) var blockStartTime: Date?
    
    init(activity: Activity) {
        self.activity = activity
        self.startTime = Date()
        self.isActive = true
        self.duration = 0
        self.lastNotificationMinute = 0
        self.isBlocked = false
        self.blockStartTime = nil
    }
}
