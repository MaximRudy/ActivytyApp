import Foundation
import Combine
import FamilyControls

@MainActor
final class BlockingStateMonitor: ObservableObject {
    
    @Published private(set) var shouldBlock = false
    
    private let appGroupsManager = AppGroupsManager.shared
    private let managedSettings = ManagedSettingsService()
    private var familyControls: FamilyControlsService
    private var monitoringTimer: Timer?
    
    init(familyControls: FamilyControlsService) {
        self.familyControls = familyControls
    }
    
    func startMonitoring() {
        monitoringTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            Task { @MainActor in
                self.checkBlockingState()
            }
        }
        print("🔍 Started blocking state monitoring")
    }
    
    func stopMonitoring() {
        monitoringTimer?.invalidate()
        monitoringTimer = nil
        shouldBlock = false
        managedSettings.clearAllSettings()
        print("⏹️ Stopped blocking state monitoring")
    }
    
    private func checkBlockingState() {
        guard let defaults = appGroupsManager.sharedDefaults else { return }
        
        let shouldBlockApps = defaults.bool(forKey: "shouldBlockApps")

        if shouldBlockApps != shouldBlock {
            shouldBlock = shouldBlockApps
            
            if shouldBlockApps {
                print("🚫 Blocking apps now (triggered by extension)")
                blockSelectedApps()
            } else {
                print("✅ Unblocking apps now (triggered by extension)")
                managedSettings.clearAllSettings()
            }
        }
    }
    
    private func blockSelectedApps() {
        let selectedApps = familyControls.selectedApplications
        let selectedCategories = familyControls.selectedCategories
        
        if !selectedApps.isEmpty {
            managedSettings.blockApplications(selectedApps)
            print("🚫 Blocked \(selectedApps.count) applications")
        }
        
        if !selectedCategories.isEmpty {
            managedSettings.blockCategories(selectedCategories)
            print("🚫 Blocked \(selectedCategories.count) categories")
        }
        
        if selectedApps.isEmpty && selectedCategories.isEmpty {
            print("❌ No apps to block - check app selection")
        }
    }
}
