import Foundation
import ManagedSettings
import FamilyControls

@MainActor
final class ManagedSettingsService: ObservableObject {
    
    private let store = ManagedSettingsStore()
    
    @Published private(set) var isBlocking = false
    @Published private(set) var blockedTokens: Set<ApplicationToken> = []
    
    func blockApplications(_ tokens: Set<ApplicationToken>) {
        guard !tokens.isEmpty else { return }
        
        store.shield.applications = tokens
        
        blockedTokens = tokens
        isBlocking = true
        
        print("Blocked \(tokens.count) application(s)")
    }
    
    func unblockAllApplications() {
        store.shield.applications = nil
        
        blockedTokens.removeAll()
        isBlocking = false
        
        print("Unblocked all applications")
    }
    
    func blockCategories(_ categories: Set<ActivityCategoryToken>) {
        guard !categories.isEmpty else { return }
        
        store.shield.applicationCategories = .specific(categories)
        
        print("Blocked \(categories.count) categories")
    }
    
    func unblockCategories() {
        store.shield.applicationCategories = Optional.none
        
        print("Unblocked all categories")
    }
    
    func setCustomShieldConfiguration() {
        store.shield.applications = blockedTokens
    }
    
    func clearAllSettings() {
        store.clearAllSettings()
        blockedTokens.removeAll()
        isBlocking = false
        
        print("Cleared all managed settings")
    }
}
