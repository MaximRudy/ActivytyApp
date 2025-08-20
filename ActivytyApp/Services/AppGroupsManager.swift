import Foundation
import ManagedSettings
import FamilyControls

final class AppGroupsManager {
    static let shared = AppGroupsManager()
    
    private let appGroupID = "group.com.activityapp.shared"
    
    private init() {}
    
    var sharedDefaults: UserDefaults? {
        UserDefaults(suiteName: appGroupID)
    }
    
    func storeSelectedApps(_ applications: Set<ApplicationToken>) {
        guard let defaults = sharedDefaults else {
            print("❌ Cannot access App Group: \(appGroupID)")
            return
        }
        
        let count = applications.count
        defaults.set(count, forKey: "selectedApps_count")
        defaults.synchronize()
        print("✅ Stored app count (\(count)) in App Group")
    }
    
    func storeSelectedCategories(_ categories: Set<ActivityCategoryToken>) {
        guard let defaults = sharedDefaults else { return }
        
        let count = categories.count
        defaults.set(count, forKey: "selectedCategories_count")
        defaults.synchronize()
        print("✅ Stored category count (\(count)) in App Group")
    }
    
    func getStoredAppCount() -> Int {
        sharedDefaults?.integer(forKey: "selectedApps_count") ?? 0
    }
    
    func getStoredCategoryCount() -> Int {
        sharedDefaults?.integer(forKey: "selectedCategories_count") ?? 0
    }
    
    func setBlockingState(_ shouldBlock: Bool) {
        guard let defaults = sharedDefaults else { return }
        
        defaults.set(shouldBlock, forKey: "shouldBlockApps")
        defaults.set(Date().timeIntervalSince1970, forKey: "blockStateTimestamp")
        defaults.synchronize()
        
        print(shouldBlock ? "🚫 Set blocking state: BLOCKED" : "✅ Set blocking state: UNBLOCKED")
    }
    
    func getBlockingState() -> Bool {
        sharedDefaults?.bool(forKey: "shouldBlockApps") ?? false
    }
    
    func clearStoredData() {
        sharedDefaults?.removeObject(forKey: "selectedApps_count")
        sharedDefaults?.removeObject(forKey: "selectedCategories_count")
        sharedDefaults?.removeObject(forKey: "shouldBlockApps")
        sharedDefaults?.removeObject(forKey: "blockStateTimestamp")
        print("🧹 Cleared App Group data")
    }
}
