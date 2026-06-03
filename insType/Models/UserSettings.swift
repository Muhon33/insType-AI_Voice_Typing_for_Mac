import Foundation

struct UserSettings {
    var hasCompletedOnboarding: Bool {
        didSet { UserDefaults.standard.set(hasCompletedOnboarding, forKey: "hasCompletedOnboarding") }
    }
    
    // Stats for Dashboard
    var totalSessions: Int {
        didSet { UserDefaults.standard.set(totalSessions, forKey: "totalSessions") }
    }
    
    var totalWords: Int {
        didSet { UserDefaults.standard.set(totalWords, forKey: "totalWords") }
    }

    init() {
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
        self.totalSessions = UserDefaults.standard.integer(forKey: "totalSessions")
        self.totalWords = UserDefaults.standard.integer(forKey: "totalWords")
    }
}
