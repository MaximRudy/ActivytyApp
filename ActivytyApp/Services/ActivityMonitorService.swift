import Foundation
import DeviceActivity
import FamilyControls
import Combine

@MainActor
final class ActivityMonitorService: ObservableObject {
    
    private let deviceActivityCenter = DeviceActivityCenter()
    private let authorizationCenter = AuthorizationCenter.shared
    
    @Published private(set) var isAuthorized = false
    @Published private(set) var availableActivities: [Activity] = []
    @Published private(set) var authorizationError: String?
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        checkAuthorization()
    }
    
    func requestAuthorization() async {
        authorizationError = nil
        
        do {
            try await authorizationCenter.requestAuthorization(for: .individual)
            isAuthorized = authorizationCenter.authorizationStatus == .approved
            
            if !isAuthorized {
                authorizationError = "Authorization denied. Enable Screen Time permissions in Settings."
            }
        } catch {
            print("Authorization failed: \(error)")
            authorizationError = "Failed to request authorization: \(error.localizedDescription)"
            isAuthorized = false
        }
    }
    
    func startMonitoring(activity: Activity) async throws {
        guard isAuthorized else {
            throw ActivityMonitorError.notAuthorized
        }
        
        let activityName = DeviceActivityName(activity.name)
        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: 0, minute: 0),
            intervalEnd: DateComponents(hour: 23, minute: 59),
            repeats: true
        )
        
        do {
            try deviceActivityCenter.startMonitoring(activityName, during: schedule)
            print("Started monitoring \(activity.name)")
        } catch {
            print("Failed to start monitoring \(activity.name): \(error)")
            throw ActivityMonitorError.monitoringFailed(error)
        }
    }
    
    func stopMonitoring(activity: Activity) {
        let activityName = DeviceActivityName(activity.name)
        deviceActivityCenter.stopMonitoring([activityName])
        print("Stopped monitoring \(activity.name)")
    }
    
    func stopAllMonitoring() {
        let activityNames = availableActivities.map { DeviceActivityName($0.name) }
        deviceActivityCenter.stopMonitoring(activityNames)
        print("Stopped all monitoring")
    }
    
    private func checkAuthorization() {
        isAuthorized = authorizationCenter.authorizationStatus == .approved
    }
}
