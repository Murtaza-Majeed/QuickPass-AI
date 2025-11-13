import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var appState: AppStateManager
    @State private var showingSettings = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Profile Header
                    profileHeader
                    
                    // Stats Overview
                    if let user = appState.currentUser {
                        statsOverview(user: user)
                    }
                    
                    // Badges Section
                    if let user = appState.currentUser {
                        badgesSection(user: user)
                    }
                    
                    // Recent Activity
                    if let user = appState.currentUser {
                        recentActivitySection(user: user)
                    }
                    
                    // Settings and Actions
                    settingsSection
                    
                    Spacer(minLength: 100)
                }
                .padding(.top)
            }
            .navigationBarHidden(true)
            .background(Color(.systemGroupedBackground))
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
        }
    }
    
    private var profileHeader: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Profile")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    if let user = appState.currentUser {
                        Text("Welcome, \(user.name)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                Button(action: {
                    showingSettings = true
                }) {
                    Image(systemName: "gear")
                        .font(.title2)
                        .foregroundColor(.blue)
                        .frame(width: 44, height: 44)
                        .background(Color.blue.opacity(0.1))
                        .clipShape(Circle())
                }
            }
            .padding(.horizontal)
            
            // User Avatar and Level
            if let user = appState.currentUser {
                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(Color.blue.opacity(0.1))
                            .frame(width: 100, height: 100)
                        
                        Text(String(user.name.prefix(1)).uppercased())
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                    }
                    
                    VStack(spacing: 4) {
                        Text(user.name)
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .foregroundColor(.orange)
                                .font(.caption)
                            
                            Text("Level \(user.currentLevel)")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        Text("\(user.overallXP) XP")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
    }
    
    private func statsOverview(user: User) -> some View {
        VStack(spacing: 16) {
            HStack {
                Text("Your Stats")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            .padding(.horizontal)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                StatCard(
                    title: "Test Readiness",
                    value: "\(user.readinessPercentage)%",
                    icon: "target",
                    color: .blue
                )
                
                StatCard(
                    title: "Current Streak",
                    value: "\(user.currentStreak) days",
                    icon: "flame.fill",
                    color: .red
                )
                
                StatCard(
                    title: "Total Quizzes",
                    value: "\(user.progressForCurrentTrack().quizHistory.count)",
                    icon: "checkmark.circle.fill",
                    color: .green
                )
                
                StatCard(
                    title: "Badges Earned",
                    value: "\(user.progressForCurrentTrack().badges.count)",
                    icon: "trophy.fill",
                    color: .yellow
                )
            }
            .padding(.horizontal)
        }
    }
    
    private func badgesSection(user: User) -> some View {
        VStack(spacing: 16) {
            HStack {
                Text("Badges")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("View All") {
                    // Show all badges
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }
            .padding(.horizontal)
            
            if user.progressForCurrentTrack().badges.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "trophy")
                        .font(.title)
                        .foregroundColor(.gray)
                    
                    Text("No badges yet")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text("Complete quizzes to earn your first badge!")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(12)
                .padding(.horizontal)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(user.progressForCurrentTrack().badges.prefix(5)) { badge in
                            BadgeCard(badge: badge)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
    
    private func recentActivitySection(user: User) -> some View {
        VStack(spacing: 16) {
            HStack {
                Text("Recent Activity")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            .padding(.horizontal)
            
            VStack(spacing: 8) {
                if user.progressForCurrentTrack().quizHistory.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "clock")
                            .font(.title)
                            .foregroundColor(.gray)
                        
                        Text("No recent activity")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(12)
                } else {
                    ForEach(user.progressForCurrentTrack().quizHistory.prefix(3)) { quiz in
                        ActivityRow(quiz: quiz)
                    }
                }
            }
            .padding(.horizontal)
        }
    }
    
    private var settingsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Settings & More")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            .padding(.horizontal)
            
            VStack(spacing: 0) {
                SettingsRow(
                    title: "Preferences",
                    icon: "slider.horizontal.3",
                    action: { showingSettings = true }
                )
                
                Divider()
                    .padding(.leading, 60)
                
                SettingsRow(
                    title: "Change Track",
                    icon: "arrow.triangle.swap",
                    action: { appState.showTrackSelector() }
                )
                
                Divider()
                    .padding(.leading, 60)
                
                SettingsRow(
                    title: "AI Coach",
                    icon: "brain.head.profile",
                    action: { appState.showAICoach() }
                )
                
                Divider()
                    .padding(.leading, 60)
                
                SettingsRow(
                    title: "Help & Support",
                    icon: "questionmark.circle",
                    action: { /* Show help */ }
                )
            }
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .padding(.horizontal)
        }
    }
}

// MARK: - Supporting Views
struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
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
        .frame(height: 100)
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct BadgeCard: View {
    let badge: Badge
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: badge.icon)
                .font(.title)
                .foregroundColor(.yellow)
                .frame(width: 60, height: 60)
                .background(Color.yellow.opacity(0.1))
                .clipShape(Circle())
            
            Text(badge.name)
                .font(.caption)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(width: 80)
    }
}

struct ActivityRow: View {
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
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(8)
    }
}

struct SettingsRow: View {
    let title: String
    let icon: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(.blue)
                    .frame(width: 30)
                
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Settings View
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var appState: AppStateManager
    
    var body: some View {
        NavigationView {
            List {
                Section("Preferences") {
                    HStack {
                        Image(systemName: "speaker.wave.3")
                        Text("Voice Mode")
                        Spacer()
                        Toggle("", isOn: .constant(true))
                    }
                    
                    HStack {
                        Image(systemName: "bell")
                        Text("Notifications")
                        Spacer()
                        Toggle("", isOn: .constant(true))
                    }
                    
                    HStack {
                        Image(systemName: "moon")
                        Text("Dark Mode")
                        Spacer()
                        Toggle("", isOn: .constant(false))
                    }
                }
                
                Section("Account") {
                    HStack {
                        Image(systemName: "person")
                        Text("Edit Profile")
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    
                    HStack {
                        Image(systemName: "crown")
                        Text("Upgrade to Pro")
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                }
                
                Section("Support") {
                    HStack {
                        Image(systemName: "questionmark.circle")
                        Text("Help Center")
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    
                    HStack {
                        Image(systemName: "envelope")
                        Text("Contact Us")
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                }
                
                Section {
                    Button("Reset Progress") {
                        // Reset user progress
                    }
                    .foregroundColor(.red)
                    
                    Button("Sign Out") {
                        // Sign out user
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Preview
#Preview {
    ProfileView()
        .environmentObject({
            let manager = AppStateManager()
            manager.loadDemoData()
            return manager
        }())
} 