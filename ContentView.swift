import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppStateManager
    
    var body: some View {
        Group {
            if appState.isFirstLaunch || appState.currentUser == nil {
                OnboardingView()
            } else {
                MainTabView()
            }
        }
        .sheet(isPresented: $appState.isAICoachPresented) {
            AICoachView()
        }
        .sheet(isPresented: $appState.isTrackSelectorPresented) {
            TrackSelectorView()
        }
        .onAppear {
            // Load demo data for development purposes
            if appState.currentUser == nil && !appState.isFirstLaunch {
                appState.loadDemoData()
            }
        }
    }
}

// MARK: - Main Tab View
struct MainTabView: View {
    @EnvironmentObject var appState: AppStateManager
    
    var body: some View {
        TabView(selection: $appState.selectedTab) {
            HomeView()
                .tabItem {
                    Image(systemName: appState.selectedTab == .home ? TabType.home.icon : TabType.home.iconOutline)
                    Text(TabType.home.rawValue)
                }
                .tag(TabType.home)
            
            LearningHubView()
                .tabItem {
                    Image(systemName: appState.selectedTab == .learn ? TabType.learn.icon : TabType.learn.iconOutline)
                    Text(TabType.learn.rawValue)
                }
                .tag(TabType.learn)
            
            PracticeView()
                .tabItem {
                    Image(systemName: appState.selectedTab == .practice ? TabType.practice.icon : TabType.practice.iconOutline)
                    Text(TabType.practice.rawValue)
                }
                .tag(TabType.practice)
            
            ProfileView()
                .tabItem {
                    Image(systemName: appState.selectedTab == .profile ? TabType.profile.icon : TabType.profile.iconOutline)
                    Text(TabType.profile.rawValue)
                }
                .tag(TabType.profile)
        }
        .tint(.blue)
    }
}

// MARK: - Onboarding View
struct OnboardingView: View {
    @EnvironmentObject var appState: AppStateManager
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var currentPage = 0
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Spacer()
                
                // App Icon and Title
                VStack(spacing: 16) {
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)
                    
                    Text("QuickPass AI")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("AI-powered certification prep")
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // User Input
                VStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("What's your name?")
                            .font(.headline)
                        
                        TextField("Enter your name", text: $name)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Email (optional)")
                            .font(.headline)
                        
                        TextField("Enter your email", text: $email)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                    }
                }
                .padding(.horizontal, 30)
                
                Spacer()
                
                // Get Started Button
                Button(action: {
                    createUser()
                }) {
                    Text("Get Started")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.blue)
                        .cornerRadius(12)
                }
                .disabled(name.isEmpty)
                .opacity(name.isEmpty ? 0.6 : 1.0)
                .padding(.horizontal, 30)
                
                // Skip Button
                Button("Skip and use demo") {
                    appState.loadDemoData()
                    appState.isFirstLaunch = false
                }
                .foregroundColor(.secondary)
                .padding(.bottom, 30)
            }
            .navigationBarHidden(true)
        }
    }
    
    private func createUser() {
        let emailToUse = email.isEmpty ? nil : email
        appState.createUser(name: name, email: emailToUse)
    }
}

// MARK: - Preview
#Preview {
    ContentView()
        .environmentObject(AppStateManager())
} 