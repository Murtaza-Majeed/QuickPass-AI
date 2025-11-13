import SwiftUI

struct LearningHubView: View {
    @EnvironmentObject var appState: AppStateManager
    @State private var selectedTab: LearningTab = .learn
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Custom Tab Bar
                customTabBar
                
                // Content
                Group {
                    switch selectedTab {
                    case .learn:
                        LearnTabView()
                    case .practice:
                        PracticeTabView()
                    case .mockTest:
                        MockTestTabView()
                    case .boostMode:
                        BoostModeTabView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .navigationBarHidden(true)
        }
    }
    
    private var headerView: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Learning Hub")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    if let user = appState.currentUser {
                        Text(user.currentTrack.rawValue)
                            .font(.subheadline)
                            .foregroundColor(.blue)
                    }
                }
                
                Spacer()
                
                Button(action: {
                    appState.showAICoach()
                }) {
                    Image(systemName: "brain.head.profile")
                        .font(.title2)
                        .foregroundColor(.blue)
                        .frame(width: 44, height: 44)
                        .background(Color.blue.opacity(0.1))
                        .clipShape(Circle())
                }
            }
            .padding(.horizontal)
            
            // Progress Overview
            if let user = appState.currentUser {
                ProgressOverviewCard(user: user)
                    .padding(.horizontal)
            }
        }
        .padding(.top)
        .background(Color(.systemGroupedBackground))
    }
    
    private var customTabBar: some View {
        HStack(spacing: 0) {
            ForEach(LearningTab.allCases, id: \.self) { tab in
                Button(action: {
                    selectedTab = tab
                }) {
                    VStack(spacing: 8) {
                        Image(systemName: tab.icon)
                            .font(.title3)
                            .foregroundColor(selectedTab == tab ? .blue : .gray)
                        
                        Text(tab.title)
                            .font(.caption)
                            .fontWeight(selectedTab == tab ? .semibold : .regular)
                            .foregroundColor(selectedTab == tab ? .blue : .gray)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .background(Color(.systemBackground))
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(.separator)),
            alignment: .bottom
        )
    }
}

// MARK: - Learning Tabs
enum LearningTab: CaseIterable {
    case learn
    case practice
    case mockTest
    case boostMode
    
    var title: String {
        switch self {
        case .learn: return "Learn"
        case .practice: return "Practice"
        case .mockTest: return "Mock Test"
        case .boostMode: return "Boost"
        }
    }
    
    var icon: String {
        switch self {
        case .learn: return "book.fill"
        case .practice: return "gamecontroller.fill"
        case .mockTest: return "doc.text.fill"
        case .boostMode: return "bolt.fill"
        }
    }
}

// MARK: - Progress Overview Card
struct ProgressOverviewCard: View {
    let user: User
    
    var currentProgress: TrackProgress {
        user.progressForCurrentTrack()
    }
    
    var body: some View {
        HStack(spacing: 20) {
            VStack(spacing: 4) {
                Text("\(currentProgress.progressPercentage)%")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
                
                Text("Complete")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            VStack(spacing: 4) {
                Text("\(currentProgress.streak)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.red)
                
                Text("Day Streak")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            VStack(spacing: 4) {
                Text("Lv \(currentProgress.xpLevel)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.orange)
                
                Text("Level")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

// MARK: - Learn Tab View
struct LearnTabView: View {
    @EnvironmentObject var appState: AppStateManager
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // AI-Led Sessions
                SectionHeader(title: "AI-Led Sessions", subtitle: "Personalized learning with AI guidance")
                
                VStack(spacing: 12) {
                    LearningCard(
                        title: "Interactive Lessons",
                        subtitle: "Learn with voice guidance and visuals",
                        icon: "person.wave.2.fill",
                        color: .blue,
                        isAvailable: true
                    ) {
                        // Navigate to interactive lessons
                    }
                    
                    LearningCard(
                        title: "Flashcards",
                        subtitle: "Quick review of key concepts",
                        icon: "rectangle.stack.fill",
                        color: .green,
                        isAvailable: true
                    ) {
                        // Navigate to flashcards
                    }
                    
                    LearningCard(
                        title: "Video Tutorials",
                        subtitle: "Visual examples and demonstrations",
                        icon: "play.rectangle.fill",
                        color: .purple,
                        isAvailable: true
                    ) {
                        // Navigate to video tutorials
                    }
                }
                .padding(.horizontal)
                
                // Study Topics
                SectionHeader(title: "Study Topics", subtitle: "Focus on specific areas")
                
                TopicsGridView()
                    .padding(.horizontal)
                
                Spacer(minLength: 100)
            }
            .padding(.top)
        }
        .background(Color(.systemGroupedBackground))
    }
}

// MARK: - Practice Tab View  
struct PracticeTabView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                SectionHeader(title: "Practice Mode", subtitle: "Test your knowledge with smart quizzes")
                
                VStack(spacing: 12) {
                    LearningCard(
                        title: "Smart Quiz",
                        subtitle: "Adaptive questions based on your progress",
                        icon: "brain.head.profile",
                        color: .blue,
                        isAvailable: true
                    ) {
                        // Start smart quiz
                    }
                    
                    LearningCard(
                        title: "Topic Practice",
                        subtitle: "Focus on specific areas",
                        icon: "target",
                        color: .orange,
                        isAvailable: true
                    ) {
                        // Topic practice
                    }
                    
                    LearningCard(
                        title: "Voice Practice",
                        subtitle: "Answer questions using voice",
                        icon: "mic.fill",
                        color: .green,
                        isAvailable: true
                    ) {
                        // Voice practice
                    }
                    
                    LearningCard(
                        title: "Scenario Practice",
                        subtitle: "Real-world driving scenarios",
                        icon: "car.2.fill",
                        color: .purple,
                        isAvailable: true
                    ) {
                        // Scenario practice
                    }
                }
                .padding(.horizontal)
                
                Spacer(minLength: 100)
            }
            .padding(.top)
        }
        .background(Color(.systemGroupedBackground))
    }
}

// MARK: - Mock Test Tab View
struct MockTestTabView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                SectionHeader(title: "Mock Tests", subtitle: "Full-length practice exams")
                
                VStack(spacing: 12) {
                    LearningCard(
                        title: "Full DMV Test",
                        subtitle: "Complete 46-question practice test",
                        icon: "doc.text.fill",
                        color: .blue,
                        isAvailable: true
                    ) {
                        // Start full test
                    }
                    
                    LearningCard(
                        title: "Quick Test",
                        subtitle: "20 questions in 10 minutes",
                        icon: "timer",
                        color: .orange,
                        isAvailable: true
                    ) {
                        // Start quick test
                    }
                    
                    LearningCard(
                        title: "Missed Questions",
                        subtitle: "Practice your weak areas",
                        icon: "exclamationmark.triangle.fill",
                        color: .red,
                        isAvailable: true
                    ) {
                        // Missed questions test
                    }
                }
                .padding(.horizontal)
                
                // Recent Test Results
                SectionHeader(title: "Recent Results", subtitle: "Track your improvement")
                
                RecentTestResultsView()
                    .padding(.horizontal)
                
                Spacer(minLength: 100)
            }
            .padding(.top)
        }
        .background(Color(.systemGroupedBackground))
    }
}

// MARK: - Boost Mode Tab View
struct BoostModeTabView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                SectionHeader(title: "Boost Mode", subtitle: "Intense prep for tomorrow's test")
                
                VStack(spacing: 12) {
                    LearningCard(
                        title: "Cram Session",
                        subtitle: "Quick review of all topics",
                        icon: "bolt.fill",
                        color: .yellow,
                        isAvailable: true
                    ) {
                        // Start cram session
                    }
                    
                    LearningCard(
                        title: "Weak Areas Focus",
                        subtitle: "Target your problem areas",
                        icon: "target",
                        color: .red,
                        isAvailable: true
                    ) {
                        // Focus on weak areas
                    }
                    
                    LearningCard(
                        title: "Final Practice",
                        subtitle: "Last-minute confidence boost",
                        icon: "checkmark.shield.fill",
                        color: .green,
                        isAvailable: true
                    ) {
                        // Final practice
                    }
                }
                .padding(.horizontal)
                
                Spacer(minLength: 100)
            }
            .padding(.top)
        }
        .background(Color(.systemGroupedBackground))
    }
}

// MARK: - Supporting Views
struct SectionHeader: View {
    let title: String
    let subtitle: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            HStack {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
            }
        }
        .padding(.horizontal)
    }
}

struct LearningCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let isAvailable: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.white)
                    .frame(width: 50, height: 50)
                    .background(color)
                    .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.leading)
                    
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(!isAvailable)
        .opacity(isAvailable ? 1.0 : 0.6)
    }
}

struct TopicsGridView: View {
    let topics = [
        ("Traffic Signs", "sign.icon"),
        ("Road Rules", "car.fill"),
        ("Safety", "shield.fill"),
        ("Parking", "parkingsign"),
        ("School Zones", "figure.walk"),
        ("Intersections", "plus")
    ]
    
    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
            ForEach(Array(topics.enumerated()), id: \.offset) { index, topic in
                TopicCard(title: topic.0, icon: topic.1)
            }
        }
    }
}

struct TopicCard: View {
    let title: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title)
                .foregroundColor(.blue)
            
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)
        }
        .frame(height: 100)
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct RecentTestResultsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(0..<3) { index in
                TestResultRow(
                    date: Date().addingTimeInterval(-Double(index * 86400)),
                    score: [85, 92, 78][index],
                    questions: 20
                )
            }
        }
    }
}

struct TestResultRow: View {
    let date: Date
    let score: Int
    let questions: Int
    
    var percentage: Int {
        Int((Double(score) / Double(questions)) * 100)
    }
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Practice Test")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(date, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text("\(score)/\(questions)")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Text("\(percentage)%")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(percentage >= 80 ? .green : percentage >= 60 ? .orange : .red)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(8)
    }
}

// MARK: - Preview
#Preview {
    LearningHubView()
        .environmentObject({
            let manager = AppStateManager()
            manager.loadDemoData()
            return manager
        }())
} 