import Foundation
import DeviceActivity

struct Activity: Identifiable, Codable, Hashable {
    enum ActivityType: String, CaseIterable, Codable {
        case app = "app"
        case website = "website"
        case category = "category"
        
        var displayName: String {
            switch self {
            case .app: return "Application"
            case .website: return "Website"
            case .category: return "Category"
            }
        }
        
        var defaultIcon: String {
            switch self {
            case .app: return "app.dashed"
            case .website: return "safari"
            case .category: return "folder"
            }
        }
    }

    var id = UUID()
    let name: String
    let bundleIdentifier: String?
    let category: String?
    let type: ActivityType
    let iconName: String
    
    init(name: String, bundleIdentifier: String?, category: String?, type: ActivityType, iconName: String? = nil) {
        self.name = name
        self.bundleIdentifier = bundleIdentifier
        self.category = category
        self.type = type
        self.iconName = iconName ?? type.defaultIcon
    }
}
