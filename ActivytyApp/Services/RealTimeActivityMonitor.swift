import Foundation
import DeviceActivity
import FamilyControls
import ManagedSettings

@MainActor
final class RealTimeActivityMonitor: ObservableObject {
    
    private let deviceActivityCenter = DeviceActivityCenter()
    private let managedSettingsService = ManagedSettingsService()
    private let familyControlsService: FamilyControlsService
    private let appGroupsManager = AppGroupsManager.shared
    
    @Published private(set) var isMonitoring = false
    @Published private(set) var currentlyBlockedApps: Set<String> = []
    @Published private(set) var monitoringError: String?
    
    private let activityName = DeviceActivityName("main-activity-monitor")
    
    init(familyControlsService: FamilyControlsService) {
        self.familyControlsService = familyControlsService
    }
    
    func startRealTimeMonitoring(for activity: Activity, sessionDuration: TimeInterval = 300) async throws {
        guard familyControlsService.isAuthorized else {
            throw ActivityMonitorError.notAuthorized
        }
        
        guard !familyControlsService.selectedApplications.isEmpty else {
            throw ActivityMonitorError.notAuthorized
        }
        
        storeSelectedTokensForExtension()
        
        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: 0, minute: 0),
            intervalEnd: DateComponents(hour: 23, minute: 59),
            repeats: true
        )
        
        let events: [DeviceActivityEvent.Name: DeviceActivityEvent] = [
            .init("1-minute-warning"): DeviceActivityEvent(
                applications: familyControlsService.selectedApplications,
                threshold: DateComponents(minute: 1)
            ),
            .init("2-minute-warning"): DeviceActivityEvent(
                applications: familyControlsService.selectedApplications,
                threshold: DateComponents(minute: 2)
            ),
            .init("3-minute-warning"): DeviceActivityEvent(
                applications: familyControlsService.selectedApplications,
                threshold: DateComponents(minute: 3)
            ),
            .init("4-minute-warning"): DeviceActivityEvent(
                applications: familyControlsService.selectedApplications,
                threshold: DateComponents(minute: 4)
            ),
            .init("5-minute-limit"): DeviceActivityEvent(
                applications: familyControlsService.selectedApplications,
                threshold: DateComponents(minute: 5)
            )
        ]
        
        do {
            try deviceActivityCenter.startMonitoring(activityName, during: schedule, events: events)
            isMonitoring = true
            monitoringError = nil
            print("✅ Started monitoring \(familyControlsService.selectedApplications.count) apps")
        } catch {
            monitoringError = "Failed to start monitoring: \(error.localizedDescription)"
            throw ActivityMonitorError.monitoringFailed(error)
        }
    }
    
    private func storeSelectedTokensForExtension() {
        appGroupsManager.storeSelectedApps(familyControlsService.selectedApplications)
        appGroupsManager.storeSelectedCategories(familyControlsService.selectedCategories)
    }
    
    func stopRealTimeMonitoring() {
        deviceActivityCenter.stopMonitoring([activityName])
        isMonitoring = false
        
        managedSettingsService.unblockAllApplications()
        managedSettingsService.unblockCategories()
        currentlyBlockedApps.removeAll()
        appGroupsManager.clearStoredData()
        
        print("⏹️ Stopped monitoring")
    }
    
    func blockActivity(_ activity: Activity) {
        if let bundleId = activity.bundleIdentifier {
            currentlyBlockedApps.insert(bundleId)
        }
    }
    
    func unblockActivity(_ activity: Activity) {
        if let bundleId = activity.bundleIdentifier {
            currentlyBlockedApps.remove(bundleId)
        }
        managedSettingsService.unblockAllApplications()
    }
}

enum ActivityMonitorError: LocalizedError {
    case notAuthorized
    case monitoringFailed(Error)
    
    var errorDescription: String? {
        switch self {
        case .notAuthorized:
            return "Authorization required"
        case .monitoringFailed(let error):
            return "Monitoring failed: \(error.localizedDescription)"
        }
    }
}
