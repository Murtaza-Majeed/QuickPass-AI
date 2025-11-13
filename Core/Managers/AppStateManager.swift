import Foundation
import SwiftUI
import Combine

// MARK: - App State Manager
@MainActor
class AppStateManager: ObservableObject {
    // MARK: - Published Properties
    @Published var currentUser: User?
    @Published var isFirstLaunch: Bool = true
    @Published var selectedTab: TabType = .home
    @Published var isAICoachPresented: Bool = false
    @Published var isTrackSelectorPresented: Bool = false
    
    // MARK: - Private Properties
    private let userDefaults = UserDefaults.standard
    private let userDataKey = "QuickPassAI_UserData"
    private let firstLaunchKey = "QuickPassAI_FirstLaunch"
    
    // MARK: - Initialization
    init() {
        loadUserData()
        checkFirstLaunch()
    }
    
    // MARK: - User Management
    func createUser(name: String, email: String? = nil) {
        let newUser = User(name: name, email: email)
        currentUser = newUser
        saveUserData()
        isFirstLaunch = false
        userDefaults.set(false, forKey: firstLaunchKey)
    }
    
    func updateUser(_ user: User) {
        currentUser = user
        saveUserData()
    }
    
    func switchTrack(to trackType: TrackType) {
        guard var user = currentUser else { return }
        user.currentTrack = trackType
        currentUser = user
        saveUserData()
    }
    
    func updateProgress(for track: TrackType, progress: TrackProgress) {
        guard var user = currentUser else { return }
        user.updateProgress(for: track, progress: progress)
        currentUser = user
        saveUserData()
    }
    
    // MARK: - Navigation Management
    func showAICoach() {
        isAICoachPresented = true
    }
    
    func hideAICoach() {
        isAICoachPresented = false
    }
    
    func showTrackSelector() {
        isTrackSelectorPresented = true
    }
    
    func hideTrackSelector() {
        isTrackSelectorPresented = false
    }
    
    func selectTab(_ tab: TabType) {
        selectedTab = tab
    }
    
    // MARK: - Quick Actions
    func startQuickSession() {
        // Logic for starting a quick 5-minute session
        // This would typically navigate to the learning hub with a quick session mode
        selectedTab = .learn
    }
    
    func addXP(_ points: Int, to track: TrackType) {
        guard var user = currentUser, 
              var progress = user.trackProgresses[track] else { return }
        
        // Add XP and check for level up
        progress.xpLevel += points / 100 // 100 XP per level
        user.overallXP += points
        
        // Update progress
        user.updateProgress(for: track, progress: progress)
        currentUser = user
        saveUserData()
    }
    
    func incrementStreak(for track: TrackType) {
        guard var user = currentUser,
              var progress = user.trackProgresses[track] else { return }
        
        progress.streak += 1
        user.totalStreak = max(user.totalStreak, progress.streak)
        
        user.updateProgress(for: track, progress: progress)
        currentUser = user
        saveUserData()
    }
    
    // MARK: - Data Persistence
    private func saveUserData() {
        guard let user = currentUser else { return }
        
        do {
            let userData = try JSONEncoder().encode(user)
            userDefaults.set(userData, forKey: userDataKey)
        } catch {
            print("Failed to save user data: \(error)")
        }
    }
    
    private func loadUserData() {
        guard let userData = userDefaults.data(forKey: userDataKey) else {
            currentUser = nil
            return
        }
        
        do {
            currentUser = try JSONDecoder().decode(User.self, from: userData)
        } catch {
            print("Failed to load user data: \(error)")
            currentUser = nil
        }
    }
    
    private func checkFirstLaunch() {
        isFirstLaunch = !userDefaults.bool(forKey: firstLaunchKey)
    }
    
    // MARK: - Demo Data
    func loadDemoData() {
        var demoUser = User(name: "Sohrab", email: "sohrab@example.com")
        
        // Set up some demo progress for DMV
        var dmvProgress = TrackProgress(trackType: .dmv)
        dmvProgress.progressPercentage = 65
        dmvProgress.xpLevel = 3
        dmvProgress.streak = 7
        dmvProgress.confidenceMeter = 72
        dmvProgress.missedTopics = ["School Zones", "Parking Rules"]
        
        // Add some demo quiz results
        dmvProgress.quizHistory = [
            QuizResult(date: Date().addingTimeInterval(-86400), score: 18, totalQuestions: 20, category: "Traffic Signs", timeSpent: 600),
            QuizResult(date: Date().addingTimeInterval(-172800), score: 15, totalQuestions: 20, category: "Road Rules", timeSpent: 720),
            QuizResult(date: Date().addingTimeInterval(-259200), score: 19, totalQuestions: 20, category: "Safety", timeSpent: 580)
        ]
        
        // Add demo badges
        dmvProgress.badges = [
            Badge(name: "First Quiz", description: "Completed your first quiz", icon: "star.fill", earnedDate: Date().addingTimeInterval(-604800), category: "Milestone"),
            Badge(name: "Week Streak", description: "7 days in a row", icon: "flame.fill", earnedDate: Date().addingTimeInterval(-86400), category: "Streak")
        ]
        
        demoUser.updateProgress(for: .dmv, progress: dmvProgress)
        demoUser.overallXP = 850
        demoUser.totalStreak = 7
        
        currentUser = demoUser
        saveUserData()
    }
}

// MARK: - Tab Navigation
enum TabType: String, CaseIterable {
    case home = "Home"
    case learn = "Learn"
    case practice = "Practice"
    case profile = "Profile"
    
    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .learn: return "book.fill"
        case .practice: return "gamecontroller.fill"
        case .profile: return "person.fill"
        }
    }
    
    var iconOutline: String {
        switch self {
        case .home: return "house"
        case .learn: return "book"
        case .practice: return "gamecontroller"
        case .profile: return "person"
        }
    }
} 