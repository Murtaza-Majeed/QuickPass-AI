import SwiftUI

struct PracticeView: View {
    @EnvironmentObject var appState: AppStateManager
    @State private var selectedPracticeMode: PracticeMode = .smartQuiz
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    headerView
                    
                    // Practice Mode Selector
                    practiceModeSelector
                    
                    // Selected Practice Mode Content
                    Group {
                        switch selectedPracticeMode {
                        case .smartQuiz:
                            SmartQuizSection()
                        case .topicPractice:
                            TopicPracticeSection()
                        case .mockTest:
                            MockTestSection()
                        case .boostMode:
                            BoostModeSection()
                        }
                    }
                    .padding(.horizontal)
                    
                    Spacer(minLength: 100)
                }
                .padding(.top)
            }
            .navigationBarHidden(true)
            .background(Color(.systemGroupedBackground))
        }
    }
    
    private var headerView: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Practice")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    if let user = appState.currentUser {
                        Text("\(user.currentTrack.rawValue) Practice")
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
            
            // Practice Stats
            if let user = appState.currentUser {
                PracticeStatsCard(user: user)
                    .padding(.horizontal)
            }
        }
    }
    
    private var practiceModeSelector: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Practice Modes")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            .padding(.horizontal)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(PracticeMode.allCases, id: \.self) { mode in
                        PracticeModeChip(
                            mode: mode,
                            isSelected: selectedPracticeMode == mode
                        ) {
                            selectedPracticeMode = mode
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

// MARK: - Practice Modes
enum PracticeMode: String, CaseIterable {
    case smartQuiz = "Smart Quiz"
    case topicPractice = "Topics"
    case mockTest = "Mock Test"
    case boostMode = "Boost"
    
    var icon: String {
        switch self {
        case .smartQuiz: return "brain.head.profile"
        case .topicPractice: return "folder.fill"
        case .mockTest: return "doc.text.fill"
        case .boostMode: return "bolt.fill"
        }
    }
    
    var description: String {
        switch self {
        case .smartQuiz: return "Adaptive questions based on your progress"
        case .topicPractice: return "Focus on specific topics"
        case .mockTest: return "Full-length practice exams"
        case .boostMode: return "Intensive last-minute prep"
        }
    }
}

// MARK: - Practice Stats Card
struct PracticeStatsCard: View {
    let user: User
    
    var currentProgress: TrackProgress {
        user.progressForCurrentTrack()
    }
    
    var averageScore: Int {
        let scores = currentProgress.quizHistory.map { $0.percentage }
        return scores.isEmpty ? 0 : scores.reduce(0, +) / scores.count
    }
    
    var totalQuizzes: Int {
        currentProgress.quizHistory.count
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Your Progress")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            HStack(spacing: 20) {
                PracticeStatCard(
                    title: "Average Score",
                    value: "\(averageScore)%",
                    icon: "chart.bar.fill",
                    color: averageScore >= 80 ? .green : averageScore >= 60 ? .orange : .red
                )
                
                PracticeStatCard(
                    title: "Quizzes Taken",
                    value: "\(totalQuizzes)",
                    icon: "checkmark.circle.fill",
                    color: .blue
                )
                
                PracticeStatCard(
                    title: "Streak",
                    value: "\(currentProgress.streak)",
                    icon: "flame.fill",
                    color: .red
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}

// MARK: - Stat Card
struct PracticeStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}

// MARK: - Practice Mode Chip
struct PracticeModeChip: View {
    let mode: PracticeMode
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                Image(systemName: mode.icon)
                    .font(.title3)
                    .foregroundColor(isSelected ? .white : .blue)
                
                Text(mode.rawValue)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(isSelected ? .white : .primary)
            }
            .frame(width: 80, height: 70)
            .background(isSelected ? Color.blue : Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(isSelected ? 0.2 : 0.1), radius: 5, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Smart Quiz Section
struct SmartQuizSection: View {
    @EnvironmentObject var appState: AppStateManager
    
    var body: some View {
        VStack(spacing: 20) {
            SectionHeaderView(
                title: "Smart Quiz",
                subtitle: "AI-powered adaptive questions"
            )
            
            VStack(spacing: 12) {
                QuizOptionCard(
                    title: "Quick Quiz",
                    subtitle: "5 questions • 3 minutes",
                    icon: "timer",
                    color: .green,
                    difficulty: "Easy",
                    action: { startQuiz(.quick) }
                )
                
                QuizOptionCard(
                    title: "Standard Quiz",
                    subtitle: "10 questions • 7 minutes",
                    icon: "brain.head.profile",
                    color: .blue,
                    difficulty: "Medium",
                    action: { startQuiz(.standard) }
                )
                
                QuizOptionCard(
                    title: "Challenge Quiz",
                    subtitle: "20 questions • 15 minutes",
                    icon: "bolt.fill",
                    color: .orange,
                    difficulty: "Hard",
                    action: { startQuiz(.challenge) }
                )
            }
            
            // Weak Areas Focus
            if let user = appState.currentUser,
               !user.progressForCurrentTrack().missedTopics.isEmpty {
                WeakAreasCard(missedTopics: user.progressForCurrentTrack().missedTopics)
            }
        }
    }
    
    private func startQuiz(_ type: QuizType) {
        // Navigate to quiz view
        print("Starting \(type.rawValue) quiz")
    }
}

// MARK: - Topic Practice Section
struct TopicPracticeSection: View {
    var body: some View {
        VStack(spacing: 20) {
            SectionHeaderView(
                title: "Topic Practice",
                subtitle: "Focus on specific areas"
            )
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                ForEach(DMVTopic.allCases, id: \.self) { topic in
                    TopicPracticeCard(topic: topic)
                }
            }
        }
    }
}

// MARK: - Mock Test Section
struct MockTestSection: View {
    var body: some View {
        VStack(spacing: 20) {
            SectionHeaderView(
                title: "Mock Tests",
                subtitle: "Full-length practice exams"
            )
            
            VStack(spacing: 12) {
                MockTestCard(
                    title: "Full DMV Test",
                    subtitle: "46 questions • 30 minutes",
                    icon: "doc.text.fill",
                    color: .blue,
                    isOfficial: true
                )
                
                MockTestCard(
                    title: "Quick Mock Test",
                    subtitle: "20 questions • 15 minutes",
                    icon: "clock.fill",
                    color: .orange,
                    isOfficial: false
                )
                
                MockTestCard(
                    title: "Failed Questions Review",
                    subtitle: "Practice your mistakes",
                    icon: "exclamationmark.triangle.fill",
                    color: .red,
                    isOfficial: false
                )
            }
        }
    }
}

// MARK: - Boost Mode Section
struct BoostModeSection: View {
    var body: some View {
        VStack(spacing: 20) {
            SectionHeaderView(
                title: "Boost Mode",
                subtitle: "Intensive prep for tomorrow's test"
            )
            
            VStack(spacing: 12) {
                BoostModeCard(
                    title: "Cram Session",
                    subtitle: "Review all topics • 30 min",
                    icon: "bolt.fill",
                    color: .yellow,
                    intensity: "High"
                )
                
                BoostModeCard(
                    title: "Weak Areas Blitz",
                    subtitle: "Target problem areas • 15 min",
                    icon: "target",
                    color: .red,
                    intensity: "Extreme"
                )
                
                BoostModeCard(
                    title: "Confidence Builder",
                    subtitle: "Easy wins before test • 10 min",
                    icon: "checkmark.shield.fill",
                    color: .green,
                    intensity: "Moderate"
                )
            }
        }
    }
}

// MARK: - Supporting Views and Models
enum QuizType: String {
    case quick = "Quick"
    case standard = "Standard"
    case challenge = "Challenge"
}

enum DMVTopic: String, CaseIterable {
    case trafficSigns = "Traffic Signs"
    case roadRules = "Road Rules"
    case safety = "Safety"
    case parking = "Parking"
    case schoolZones = "School Zones"
    case intersections = "Intersections"
    case speedLimits = "Speed Limits"
    case rightOfWay = "Right of Way"
    
    var icon: String {
        switch self {
        case .trafficSigns: return "sign.marker"
        case .roadRules: return "car.fill"
        case .safety: return "shield.fill"
        case .parking: return "parkingsign"
        case .schoolZones: return "figure.walk"
        case .intersections: return "plus"
        case .speedLimits: return "speedometer"
        case .rightOfWay: return "arrow.triangle.turn.up.right.diamond.fill"
        }
    }
}

struct SectionHeaderView: View {
    let title: String
    let subtitle: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(.title2)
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
    }
}

struct QuizOptionCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let difficulty: String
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
                    
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack {
                    Text(difficulty)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(color.opacity(0.1))
                        .cornerRadius(4)
                    
                    Image(systemName: "chevron.right")
                        .foregroundColor(.secondary)
                        .font(.caption)
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct WeakAreasCard: View {
    let missedTopics: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.orange)
                
                Text("Focus on Weak Areas")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
            }
            
            Text("Based on your recent performance:")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            ForEach(missedTopics.prefix(3), id: \.self) { topic in
                HStack {
                    Text("• \(topic)")
                        .font(.subheadline)
                    Spacer()
                }
            }
            
            Button("Practice Weak Areas") {
                // Navigate to weak areas practice
            }
            .font(.subheadline)
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 36)
            .background(Color.orange)
            .cornerRadius(8)
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .cornerRadius(12)
    }
}

struct TopicPracticeCard: View {
    let topic: DMVTopic
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: topic.icon)
                .font(.title)
                .foregroundColor(.blue)
            
            Text(topic.rawValue)
                .font(.subheadline)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)
            
            Button("Practice") {
                // Navigate to topic practice
            }
            .font(.caption)
            .foregroundColor(.blue)
        }
        .frame(height: 120)
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct MockTestCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let isOfficial: Bool
    
    var body: some View {
        Button(action: {
            // Start mock test
        }) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.white)
                    .frame(width: 50, height: 50)
                    .background(color)
                    .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(title)
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        if isOfficial {
                            Text("OFFICIAL")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.green)
                                .cornerRadius(4)
                        }
                    }
                    
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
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
    }
}

struct BoostModeCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let intensity: String
    
    var body: some View {
        Button(action: {
            // Start boost mode
        }) {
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
                    
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack {
                    Text(intensity)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(color.opacity(0.1))
                        .cornerRadius(4)
                    
                    Image(systemName: "chevron.right")
                        .foregroundColor(.secondary)
                        .font(.caption)
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Preview
#Preview {
    PracticeView()
        .environmentObject({
            let manager = AppStateManager()
            manager.loadDemoData()
            return manager
        }())
} 