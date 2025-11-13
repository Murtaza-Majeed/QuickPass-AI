import SwiftUI

struct TrackSelectorView: View {
    @EnvironmentObject var appState: AppStateManager
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTrack: TrackType
    
    init() {
        _selectedTrack = State(initialValue: .dmv)
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 16) {
                    Image(systemName: "target")
                        .font(.system(size: 50))
                        .foregroundColor(.blue)
                    
                    Text("Choose Your Track")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("Select the certification you want to prepare for")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 20)
                .padding(.horizontal)
                
                // Track List
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(TrackType.allCases) { track in
                            TrackCard(
                                track: track,
                                isSelected: selectedTrack == track,
                                isCurrentTrack: appState.currentUser?.currentTrack == track,
                                progress: appState.currentUser?.trackProgresses[track]
                            ) {
                                selectedTrack = track
                            }
                        }
                    }
                    .padding()
                }
                
                // Bottom Action Buttons
                VStack(spacing: 12) {
                    Button(action: {
                        if selectedTrack != appState.currentUser?.currentTrack {
                            appState.switchTrack(to: selectedTrack)
                        }
                        dismiss()
                    }) {
                        Text(selectedTrack == appState.currentUser?.currentTrack ? "Continue" : "Switch Track")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(selectedTrack.isActive ? Color.blue : Color.gray)
                            .cornerRadius(12)
                    }
                    .disabled(!selectedTrack.isActive)
                    
                    if !selectedTrack.isActive {
                        Text("Coming Soon")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            selectedTrack = appState.currentUser?.currentTrack ?? .dmv
        }
    }
}

// MARK: - Track Card
struct TrackCard: View {
    let track: TrackType
    let isSelected: Bool
    let isCurrentTrack: Bool
    let progress: TrackProgress?
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 16) {
                HStack {
                    // Icon
                    Image(systemName: track.icon)
                        .font(.title)
                        .foregroundColor(track.isActive ? .blue : .gray)
                        .frame(width: 50, height: 50)
                        .background(
                            (track.isActive ? Color.blue : Color.gray)
                                .opacity(0.1)
                        )
                        .clipShape(Circle())
                    
                    // Track Info
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(track.rawValue)
                                .font(.headline)
                                .foregroundColor(.primary)
                            
                            if isCurrentTrack {
                                Text("CURRENT")
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 2)
                                    .background(Color.blue)
                                    .cornerRadius(4)
                            }
                            
                            if !track.isActive {
                                Text("COMING SOON")
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 2)
                                    .background(Color.gray)
                                    .cornerRadius(4)
                            }
                        }
                        
                        Text(track.description)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.leading)
                    }
                    
                    Spacer()
                    
                    // Selection Indicator
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.title2)
                        .foregroundColor(isSelected ? .blue : .gray.opacity(0.5))
                }
                
                // Progress Info (if available)
                if let progress = progress, progress.progressPercentage > 0 {
                    VStack(spacing: 8) {
                        HStack {
                            Text("Progress")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            Spacer()
                            
                            Text("\(progress.progressPercentage)%")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.blue)
                        }
                        
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                Rectangle()
                                    .fill(Color.gray.opacity(0.2))
                                    .frame(height: 4)
                                    .cornerRadius(2)
                                
                                Rectangle()
                                    .fill(Color.blue)
                                    .frame(
                                        width: geometry.size.width * CGFloat(progress.progressPercentage) / 100,
                                        height: 4
                                    )
                                    .cornerRadius(2)
                            }
                        }
                        .frame(height: 4)
                        
                        // Stats
                        HStack {
                            StatBadge(
                                icon: "star.fill",
                                value: "\(progress.xpLevel)",
                                label: "Level",
                                color: .orange
                            )
                            
                            StatBadge(
                                icon: "flame.fill",
                                value: "\(progress.streak)",
                                label: "Streak",
                                color: .red
                            )
                            
                            StatBadge(
                                icon: "trophy.fill",
                                value: "\(progress.badges.count)",
                                label: "Badges",
                                color: .yellow
                            )
                            
                            Spacer()
                        }
                    }
                }
            }
            .padding(20)
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        isSelected ? Color.blue : Color.clear,
                        lineWidth: 2
                    )
            )
            .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
            .scaleEffect(isSelected ? 1.02 : 1.0)
            .animation(.easeInOut(duration: 0.2), value: isSelected)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(!track.isActive)
        .opacity(track.isActive ? 1.0 : 0.6)
    }
}

// MARK: - Stat Badge
struct StatBadge: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(color)
            
            Text(value)
                .font(.caption)
                .fontWeight(.semibold)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.1))
        .cornerRadius(8)
    }
}

// MARK: - Preview
#Preview {
    TrackSelectorView()
        .environmentObject({
            let manager = AppStateManager()
            manager.loadDemoData()
            return manager
        }())
} 