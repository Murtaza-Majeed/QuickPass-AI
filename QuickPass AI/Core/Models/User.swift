import Foundation

// MARK: - User Model
struct User: Codable, Identifiable {
    let id = UUID()
    var name: String
    var email: String?
    var currentTrack: TrackType
    var trackProgresses: [TrackType: TrackProgress]
    var overallXP: Int
    var totalStreak: Int
    var preferences: UserPreferences
    var subscriptionType: SubscriptionType
    var dateJoined: Date
    
    init(name: String, email: String? = nil) {
        self.name = name
        self.email = email
        self.currentTrack = .dmv
        self.trackProgresses = [:]
        self.overallXP = 0
        self.totalStreak = 0
        self.preferences = UserPreferences()
        self.subscriptionType = .free
        self.dateJoined = Date()
        
        // Initialize progress for all tracks
        for trackType in TrackType.allCases {
            self.trackProgresses[trackType] = TrackProgress(trackType: trackType)
        }
    }
    
    // MARK: - Helper Methods
    func progressForCurrentTrack() -> TrackProgress {
        return trackProgresses[currentTrack] ?? TrackProgress(trackType: currentTrack)
    }
    
    mutating func updateProgress(for track: TrackType, progress: TrackProgress) {
        trackProgresses[track] = progress
    }
    
    var readinessPercentage: Int {
        progressForCurrentTrack().progressPercentage
    }
    
    var currentLevel: Int {
        progressForCurrentTrack().xpLevel
    }
    
    var currentStreak: Int {
        progressForCurrentTrack().streak
    }
}

// MARK: - User Preferences
struct UserPreferences: Codable {
    var languageCode: String
    var voiceEnabled: Bool
    var notificationsEnabled: Bool
    var notificationSchedule: NotificationSchedule
    var learningStyle: LearningStyle
    var darkModeEnabled: Bool
    var soundEnabled: Bool
    
    init() {
        self.languageCode = "en"
        self.voiceEnabled = true
        self.notificationsEnabled = true
        self.notificationSchedule = .daily
        self.learningStyle = .balanced
        self.darkModeEnabled = false
        self.soundEnabled = true
    }
}

// MARK: - Supporting Enums
enum SubscriptionType: String, Codable {
    case free = "Free"
    case pro = "Pro"
    
    var features: [String] {
        switch self {
        case .free:
            return ["Basic practice questions", "Progress tracking", "Limited AI coaching"]
        case .pro:
            return ["Unlimited practice", "Advanced AI coaching", "Mock tests", "Voice mode", "Priority support"]
        }
    }
}

enum NotificationSchedule: String, CaseIterable, Codable {
    case never = "Never"
    case daily = "Daily"
    case threeTimesWeek = "3x per week"
    case weekdays = "Weekdays only"
    case custom = "Custom"
    
    var description: String {
        switch self {
        case .never: return "No notifications"
        case .daily: return "Every day at 9 AM"
        case .threeTimesWeek: return "Monday, Wednesday, Friday"
        case .weekdays: return "Monday through Friday"
        case .custom: return "Custom schedule"
        }
    }
}

enum LearningStyle: String, CaseIterable, Codable {
    case visual = "Visual"
    case audio = "Audio"
    case textHeavy = "Text Heavy"
    case balanced = "Balanced"
    
    var description: String {
        switch self {
        case .visual: return "Learn with images and diagrams"
        case .audio: return "Learn through voice and sound"
        case .textHeavy: return "Learn through detailed text"
        case .balanced: return "Mix of all learning styles"
        }
    }
    
    var icon: String {
        switch self {
        case .visual: return "eye.fill"
        case .audio: return "speaker.wave.3.fill"
        case .textHeavy: return "textformat"
        case .balanced: return "slider.horizontal.3"
        }
    }
} 