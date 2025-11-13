import Foundation

// MARK: - Track Types
enum TrackType: String, CaseIterable, Identifiable, Codable {
    case dmv = "DMV"
    case citizenship = "Citizenship"
    case foodHandler = "Food Handler"
    case cprFirstAid = "CPR / First Aid"
    case securityGuard = "Security Guard"
    case tsaTravel = "TSA / Travel ID"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .dmv: return "car.fill"
        case .citizenship: return "flag.fill"
        case .foodHandler: return "fork.knife"
        case .cprFirstAid: return "medical.thermometer.fill"
        case .securityGuard: return "shield.fill"
        case .tsaTravel: return "airplane"
        }
    }
    
    var isActive: Bool {
        // Only DMV is active for now
        self == .dmv
    }
    
    var description: String {
        switch self {
        case .dmv: return "Driver's License Test Preparation"
        case .citizenship: return "U.S. Citizenship Test"
        case .foodHandler: return "Food Safety Certification"
        case .cprFirstAid: return "CPR & First Aid Certification"
        case .securityGuard: return "Security Guard License"
        case .tsaTravel: return "TSA PreCheck & Travel ID"
        }
    }
}

// MARK: - Track Progress Model
struct TrackProgress: Codable, Identifiable {
    let id = UUID()
    let trackType: TrackType
    var progressPercentage: Int
    var xpLevel: Int
    var streak: Int
    var quizHistory: [QuizResult]
    var missedTopics: [String]
    var sessionLogs: [StudySession]
    var voiceModeEnabled: Bool
    var confidenceMeter: Int
    var badges: [Badge]
    
    init(trackType: TrackType) {
        self.trackType = trackType
        self.progressPercentage = 0
        self.xpLevel = 1
        self.streak = 0
        self.quizHistory = []
        self.missedTopics = []
        self.sessionLogs = []
        self.voiceModeEnabled = false
        self.confidenceMeter = 0
        self.badges = []
    }
}

// MARK: - Supporting Models
struct QuizResult: Codable, Identifiable {
    let id = UUID()
    let date: Date
    let score: Int
    let totalQuestions: Int
    let category: String
    let timeSpent: TimeInterval
    
    var percentage: Int {
        Int((Double(score) / Double(totalQuestions)) * 100)
    }
}

struct StudySession: Codable, Identifiable {
    let id = UUID()
    let date: Date
    let duration: TimeInterval
    let topicsStudied: [String]
    let questionsAnswered: Int
    let correctAnswers: Int
}

struct Badge: Codable, Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let icon: String
    let earnedDate: Date
    let category: String
} 