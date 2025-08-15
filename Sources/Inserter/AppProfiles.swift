import Foundation
import Logging

class AppProfileManager: ObservableObject {
    @Published var profiles: [String: AppProfile] = [:]
    
    private let logger = Logger(label: "AppProfileManager")
    private let userDefaults = UserDefaults.standard
    private let profilesKey = "AppProfiles"
    
    init() {
        loadProfiles()
        setupDefaultProfiles()
    }
    
    private func loadProfiles() {
        if let data = userDefaults.data(forKey: profilesKey),
           let decoded = try? JSONDecoder().decode([String: AppProfile].self, from: data) {
            profiles = decoded
            logger.info("Loaded \(profiles.count) app profiles")
        }
    }
    
    private func setupDefaultProfiles() {
        // Add default profiles if they don't exist
        for profile in AppProfiles.commonProfiles {
            if profiles[profile.bundleId] == nil {
                profiles[profile.bundleId] = profile
            }
        }
        saveProfiles()
    }
    
    func saveProfiles() {
        do {
            let data = try JSONEncoder().encode(profiles)
            userDefaults.set(data, forKey: profilesKey)
            logger.info("Saved \(profiles.count) app profiles")
        } catch {
            logger.error("Failed to save profiles: \(error)")
        }
    }
    
    func getProfile(for bundleId: String?) -> AppProfile {
        guard let bundleId = bundleId else {
            return AppDefaults.defaultProfile
        }
        
        return profiles[bundleId] ?? AppDefaults.defaultProfile
    }
    
    func setProfile(_ profile: AppProfile, for bundleId: String) {
        profiles[bundleId] = profile
        saveProfiles()
        logger.info("Updated profile for \(bundleId)")
    }
    
    func removeProfile(for bundleId: String) {
        profiles.removeValue(forKey: bundleId)
        saveProfiles()
        logger.info("Removed profile for \(bundleId)")
    }
    
    func detectCurrentApp() -> String? {
        return NSWorkspace.shared.frontmostApplication?.bundleIdentifier
    }
    
    func getAppName(for bundleId: String) -> String {
        // Try to get the app name from bundle
        if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleId),
           let bundle = Bundle(url: url),
           let name = bundle.localizedInfoDictionary?["CFBundleDisplayName"] as? String ??
                     bundle.infoDictionary?["CFBundleDisplayName"] as? String ??
                     bundle.infoDictionary?["CFBundleName"] as? String {
            return name
        }
        
        // Fallback to bundle ID
        return bundleId.components(separatedBy: ".").last?.capitalized ?? bundleId
    }
    
    func createProfileForCurrentApp() -> AppProfile? {
        guard let bundleId = detectCurrentApp() else {
            return nil
        }
        
        let profile = AppProfile(bundleId: bundleId)
        setProfile(profile, for: bundleId)
        return profile
    }
}