import DeviceActivity
import ManagedSettings
import UserNotifications
import Foundation

class DeviceActivityMonitorExtension: DeviceActivityMonitor {
    private let store = ManagedSettingsStore()
    private let appGroupID = "group.com.activityapp.shared"
    
    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        print("Monitoring started: \(activity)")
        store.clearAllSettings()
        setBlockingState(false)
    }
    
    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        store.clearAllSettings()
        setBlockingState(false)
        print("Monitoring ended: \(activity)")
    }
    
    override func eventDidReachThreshold(_ event: DeviceActivityEvent.Name, activity: DeviceActivityName) {
        super.eventDidReachThreshold(event, activity: activity)
        
        print("Event: \(event.rawValue)")
        
        switch event.rawValue {
        case "1-minute-warning":
            sendNotification(title: "1 Minute Used", body: "You've been using selected apps for 1 minute")
            
        case "2-minute-warning":
            sendNotification(title: "2 Minutes Used", body: "You've been using selected apps for 2 minutes")
            
        case "3-minute-warning":
            sendNotification(title: "3 Minutes Used", body: "You've been using selected apps for 3 minutes")
            
        case "4-minute-warning":
            sendNotification(title: "4 Minutes Used", body: "You've been using selected apps for 4 minutes - blocking soon!")
            
        case "5-minute-limit":
            print("Triggering block sequence")
            sendNotification(title: "Apps Blocked", body: "Apps blocked for 1 minute. Take a break!")
            setBlockingState(true)
            scheduleUnblock()
            
        default:
            break
        }
    }
    
    private func setBlockingState(_ shouldBlock: Bool) {
        guard let defaults = UserDefaults(suiteName: appGroupID) else {
            print("Cannot access App Group for blocking state")
            return
        }
        
        defaults.set(shouldBlock, forKey: "shouldBlockApps")
        defaults.set(Date().timeIntervalSince1970, forKey: "blockStateTimestamp")
        defaults.synchronize()
        
        print(shouldBlock ? "Extension: Set BLOCK state" : "Extension: Set UNBLOCK state")
    }
    
    private func scheduleUnblock() {
        print("Extension: Scheduling unblock in 60 seconds")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 60) {
            print("Extension: Unblocking now")
            self.store.clearAllSettings()
            self.setBlockingState(false)
            self.sendNotification(title: "Apps Unblocked", body: "Apps are now available. Timer reset.")
        }
    }
    
    private func sendNotification(title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.interruptionLevel = .timeSensitive
        
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Extension notification failed: \(error)")
            } else {
                print("Extension notification sent: \(title)")
            }
        }
    }
}
