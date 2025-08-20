import Foundation
import Combine
import SwiftUI
import FamilyControls

@MainActor
final class ActivityTrackingViewModel: ObservableObject {
    
    @Published private(set) var currentSession: ActivitySession?
    @Published private(set) var isTracking = false
    @Published var showBlockingView = false
    @Published private(set) var isAuthorized = false
    @Published private(set) var error: String?
    @Published private(set) var useRealTimeMonitoring = false
    @Published private(set) var realAppSelection: FamilyActivitySelection?
    @Published private(set) var isRealMonitoringActive = false
    
    private let activityMonitor = ActivityMonitorService()
    private let notificationService = NotificationService()
    private let familyControls = FamilyControlsService()
    private let managedSettings = ManagedSettingsService()
    private let realTimeMonitor: RealTimeActivityMonitor
    private let appGroupsManager = AppGroupsManager.shared
    private let blockingStateMonitor: BlockingStateMonitor
    
    private var cancellables = Set<AnyCancellable>()
    
    var isAuthorizationRequired: Bool {
        !activityMonitor.isAuthorized
    }
    
    init() {
        self.realTimeMonitor = RealTimeActivityMonitor(familyControlsService: familyControls)
        self.blockingStateMonitor = BlockingStateMonitor(familyControls: familyControls)
        setupBindings()
    }
    
    func requestAuthorization() async {
        error = nil
        
        await activityMonitor.requestAuthorization()
        await familyControls.requestAuthorization()
        
        useRealTimeMonitoring = familyControls.isAuthorized
        
        print("Authorization Status:")
        print("  Activity Monitor: \(activityMonitor.isAuthorized)")
        print("  Family Controls: \(familyControls.isAuthorized)")
        print("  Real-time monitoring: \(useRealTimeMonitoring)")
        
        if !familyControls.isAuthorized {
            print("Family Controls unavailable - but app picker will still work")
        }
    }
    
    func startRealMonitoring(with selection: FamilyActivitySelection) {
        realAppSelection = selection
        
        familyControls.selectApplications(selection.applicationTokens)
        familyControls.selectCategories(selection.categoryTokens)
        
        appGroupsManager.storeSelectedApps(selection.applicationTokens)
        appGroupsManager.storeSelectedCategories(selection.categoryTokens)
        
        print("Real monitoring setup:")
        print("  Apps: \(selection.applicationTokens.count)")
        print("  Categories: \(selection.categoryTokens.count)")
        print("  Data stored in App Groups for extension access")
        
        isRealMonitoringActive = true
        
        Task {
            await startTracking()
        }
    }
    
    func startTracking() async {
        guard isRealMonitoringActive && !familyControls.selectedApplications.isEmpty else {
            error = "Please select apps to monitor first"
            return
        }
        
        let activity = Activity(
            name: "Selected Apps (\(familyControls.selectedApplications.count))",
            bundleIdentifier: nil,
            category: nil,
            type: .app,
            iconName: "app.dashed"
        )
        
        error = nil
        
        do {
            try await realTimeMonitor.startRealTimeMonitoring(for: activity)
            print("Started monitoring \(familyControls.selectedApplications.count) apps")
            
            currentSession = ActivitySession(activity: activity)
            isTracking = true
            
            blockingStateMonitor.startMonitoring()
            
        } catch {
            self.error = error.localizedDescription
            print("Failed to start tracking: \(error)")
        }
    }
    
    func stopTracking() {
        isTracking = false
        showBlockingView = false
        
        realTimeMonitor.stopRealTimeMonitoring()
        blockingStateMonitor.stopMonitoring()
        managedSettings.clearAllSettings()
        appGroupsManager.clearStoredData()
        
        notificationService.removeAllDeliveredNotifications()
        
        if let session = currentSession {
            notificationService.sendUnblockNotification(activityName: session.activity.name)
        }
        
        currentSession = nil
        print("Stopped tracking")
    }
    
    func stopRealMonitoring() {
        stopTracking()
        
        isRealMonitoringActive = false
        managedSettings.clearAllSettings()
        familyControls.clearSelections()
        realAppSelection = nil
        appGroupsManager.clearStoredData()
        print("Stopped real monitoring and cleared selection")
    }
    
    func clearError() {
        error = nil
    }
    
    private func setupBindings() {
        activityMonitor.$isAuthorized
            .receive(on: DispatchQueue.main)
            .assign(to: &$isAuthorized)
        
        activityMonitor.$authorizationError
            .receive(on: DispatchQueue.main)
            .compactMap { $0 }
            .assign(to: &$error)
        
        familyControls.$isAuthorized
            .receive(on: DispatchQueue.main)
            .assign(to: &$useRealTimeMonitoring)
    }
}
