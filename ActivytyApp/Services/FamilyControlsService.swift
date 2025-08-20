import Foundation
import FamilyControls
import ManagedSettings
import DeviceActivity

@MainActor
final class FamilyControlsService: ObservableObject {
    
    @Published private(set) var isAuthorized = false
    @Published private(set) var selectedApplications: Set<ApplicationToken> = []
    @Published private(set) var selectedCategories: Set<ActivityCategoryToken> = []
    @Published private(set) var authorizationError: String?
    
    private let authorizationCenter = AuthorizationCenter.shared
    
    init() {
        checkAuthorizationStatus()
    }
    
    func requestAuthorization() async {
        authorizationError = nil
        
        do {
            try await authorizationCenter.requestAuthorization(for: .individual)
            isAuthorized = authorizationCenter.authorizationStatus == .approved
            
            if !isAuthorized {
                authorizationError = "Family Controls authorization denied. Enable in Settings > Screen Time > Family Controls."
            }
        } catch {
            print("Family Controls authorization failed: \(error)")
            authorizationError = "Failed to request Family Controls authorization: \(error.localizedDescription)"
            isAuthorized = false
        }
    }
    
    func selectApplications(_ tokens: Set<ApplicationToken>) {
        selectedApplications = tokens
        print("Selected \(tokens.count) applications for monitoring")
    }
    
    func selectCategories(_ tokens: Set<ActivityCategoryToken>) {
        selectedCategories = tokens
        print("Selected \(tokens.count) categories for monitoring")
    }
    
    func clearSelections() {
        selectedApplications.removeAll()
        selectedCategories.removeAll()
        print("Cleared all selections")
    }
    
    private func checkAuthorizationStatus() {
        isAuthorized = authorizationCenter.authorizationStatus == .approved
    }
}
