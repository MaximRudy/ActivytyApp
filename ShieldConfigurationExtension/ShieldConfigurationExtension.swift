import ManagedSettings
import ManagedSettingsUI
import UIKit

class ShieldConfigurationExtension: ShieldConfigurationDataSource {
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        return ShieldConfiguration(
            backgroundBlurStyle: UIBlurEffect.Style.systemThickMaterial,
            backgroundColor: UIColor.systemRed.withAlphaComponent(0.8),
            icon: UIImage(systemName: "hand.raised.fill"),
            title: ShieldConfiguration.Label(
                text: "App Blocked",
                color: UIColor.white
            ),
            subtitle: ShieldConfiguration.Label(
                text: "This app is temporarily blocked. Take a break!",
                color: UIColor.white.withAlphaComponent(0.8)
            ),
            primaryButtonLabel: ShieldConfiguration.Label(
                text: "Return to Main App",
                color: UIColor.white
            ),
            primaryButtonBackgroundColor: UIColor.systemBlue,
            secondaryButtonLabel: nil
        )
    }
    
    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        return ShieldConfiguration(
            backgroundBlurStyle: UIBlurEffect.Style.systemThickMaterial,
            backgroundColor: UIColor.systemOrange.withAlphaComponent(0.8),
            icon: UIImage(systemName: "folder.badge.minus"),
            title: ShieldConfiguration.Label(
                text: "Category Blocked",
                color: UIColor.white
            ),
            subtitle: ShieldConfiguration.Label(
                text: "Apps in this category are temporarily blocked.",
                color: UIColor.white.withAlphaComponent(0.8)
            ),
            primaryButtonLabel: ShieldConfiguration.Label(
                text: "Return to Main App",
                color: UIColor.white
            ),
            primaryButtonBackgroundColor: UIColor.systemOrange,
            secondaryButtonLabel: nil
        )
    }
    
    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        return ShieldConfiguration(
            backgroundBlurStyle: UIBlurEffect.Style.systemThickMaterial,
            backgroundColor: UIColor.systemPurple.withAlphaComponent(0.8),
            icon: UIImage(systemName: "globe.badge.chevron.backward"),
            title: ShieldConfiguration.Label(
                text: "Website Blocked",
                color: UIColor.white
            ),
            subtitle: ShieldConfiguration.Label(
                text: "This website is temporarily blocked.",
                color: UIColor.white.withAlphaComponent(0.8)
            ),
            primaryButtonLabel: ShieldConfiguration.Label(
                text: "Return to Main App",
                color: UIColor.white
            ),
            primaryButtonBackgroundColor: UIColor.systemPurple,
            secondaryButtonLabel: nil
        )
    }
}
