import SwiftUI

struct HomeView: View {
    @EnvironmentObject var appState: AppStateManager
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header with AI Coach button
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Welcome back,")
                                .font(.title2)
                                .foregroundColor(.secondary)
                            
                            Text(appState.currentUser?.name ?? "User")
                                .font(.largeTitle)
                                .fontWeight(.bold)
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
                    
                    // Status Summary Card
                    if let user = appState.currentUser {
                        StatusSummaryCard(user: user)
                            .padding(.horizontal)
                    }
                    
                    // Current Track Progress
                    if let user = appState.currentUser {
                        CurrentTrackCard(user: user)
                            .padding(.horizontal)
                    }
                    
                    // Quick Actions
                    QuickActionsSection()
                        .padding(.horizontal)
                    
                    // Recent Activity
                    if let user = appState.currentUser {
                        RecentActivitySection(user: user)
                            .padding(.horizontal)
                    }
                    
                    Spacer(minLength: 100) // Bottom padding for tab bar
                }
                .padding(.top)
            }
            .navigationBarHidden(true)
            .refreshable {
                // Refresh user data
            }
        }
    }
}

// MARK: - Status Summary Card
struct StatusSummaryCard: View {
    let user: User
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading) {
                    Text("You're \(user.readinessPercentage)% ready")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text("for the \(user.currentTrack.rawValue) test")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: user.currentTrack.icon)
                    .font(.title)
                    .foregroundColor(.blue)
            }
            
            // Progress Bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 8)
                        .cornerRadius(4)
                    
                    Rectangle()
                        .fill(LinearGradient(
                            gradient: Gradient(colors: [.blue, .purple]),
                            startPoint: .leading,
                            endPoint: .trailing
                        ))
                        .frame(width: geometry.size.width * CGFloat(user.readinessPercentage) / 100, height: 8)
                        .cornerRadius(4)
                }
            }
            .frame(height: 8)
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}

// MARK: - Current Track Card
struct CurrentTrackCard: View {
    let user: User
    @EnvironmentObject var appState: AppStateManager
    
    var currentProgress: TrackProgress {
        user.progressForCurrentTrack()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Current Track")
                    .font(.headline)
                
                Spacer()
                
                Button("Change") {
                    appState.showTrackSelector()
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }
            
            HStack {
                Image(systemName: user.currentTrack.icon)
                    .font(.title2)
                    .foregroundColor(.blue)
                    .frame(width: 44, height: 44)
                    .background(Color.blue.opacity(0.1))
                    .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(user.currentTrack.rawValue)
                        .font(.title3)
                        .fontWeight(.semibold)
                    
                    Text(user.currentTrack.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            
            // Stats Row
            HStack(spacing: 20) {
                StatItem(title: "Level", value: "\(currentProgress.xpLevel)", icon: "star.fill", color: .orange)
                StatItem(title: "Streak", value: "\(currentProgress.streak)", icon: "flame.fill", color: .red)
                StatItem(title: "Confidence", value: "\(currentProgress.confidenceMeter)%", icon: "brain.head.profile", color: .purple)
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}

// MARK: - Stat Item
struct StatItem: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            
            Text(value)
                .font(.headline)
                .fontWeight(.semibold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Quick Actions Section
struct QuickActionsSection: View {
    @EnvironmentObject var appState: AppStateManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quick Actions")
                .font(.headline)
            
            VStack(spacing: 12) {
                QuickActionButton(
                    title: "Start Quick Session",
                    subtitle: "Smart 5-min session",
                    icon: "play.fill",
                    color: .green
                ) {
                    appState.startQuickSession()
                }
                
                QuickActionButton(
                    title: "Practice Quiz",
                    subtitle: "Test your knowledge",
                    icon: "questionmark.circle.fill",
                    color: .blue
                ) {
                    appState.selectTab(.practice)
                }
                
                QuickActionButton(
                    title: "AI Coach",
                    subtitle: "Get personalized help",
                    icon: "brain.head.profile",
                    color: .purple
                ) {
                    appState.showAICoach()
                }
            }
        }
    }
}

// MARK: - Quick Action Button
struct QuickActionButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(color)
                    .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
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

// MARK: - Recent Activity Section
struct RecentActivitySection: View {
    let user: User
    
    var recentQuizzes: [QuizResult] {
        user.progressForCurrentTrack().quizHistory.prefix(3).map { $0 }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Recent Activity")
                .font(.headline)
            
            if recentQuizzes.isEmpty {
                Text("No recent activity")
                    .foregroundColor(.secondary)
                    .italic()
            } else {
                VStack(spacing: 8) {
                    ForEach(recentQuizzes) { quiz in
                        RecentActivityItem(quiz: quiz)
                    }
                }
            }
        }
    }
}

// MARK: - Recent Activity Item
struct RecentActivityItem: View {
    let quiz: QuizResult
    
    var body: some View {
        HStack {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(quiz.percentage >= 80 ? .green : quiz.percentage >= 60 ? .orange : .red)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(quiz.category)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(quiz.date, style: .relative)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text("\(quiz.percentage)%")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(quiz.percentage >= 80 ? .green : quiz.percentage >= 60 ? .orange : .red)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Preview
#Preview {
    HomeView()
        .environmentObject({
            let manager = AppStateManager()
            manager.loadDemoData()
            return manager
        }())
} 