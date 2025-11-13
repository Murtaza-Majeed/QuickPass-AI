import SwiftUI

struct AICoachView: View {
    @EnvironmentObject var appState: AppStateManager
    @Environment(\.dismiss) private var dismiss
    @State private var messageText: String = ""
    @State private var messages: [ChatMessage] = []
    @State private var isTyping: Bool = false
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Messages
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            // Welcome message if no messages
                            if messages.isEmpty {
                                welcomeMessage
                            }
                            
                            // Chat messages
                            ForEach(messages) { message in
                                ChatMessageRow(message: message)
                            }
                            
                            // Typing indicator
                            if isTyping {
                                TypingIndicator()
                            }
                        }
                        .padding()
                    }
                    .onChange(of: messages.count) { _ in
                        if let lastMessage = messages.last {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                }
                
                // Input area
                inputArea
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            loadInitialMessages()
        }
    }
    
    private var headerView: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .font(.title)
                    .foregroundColor(.blue)
                    .frame(width: 50, height: 50)
                    .background(Color.blue.opacity(0.1))
                    .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("AI Coach")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text("Your personal tutor")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            .padding(.horizontal)
            
            // Quick action buttons
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(QuickAction.allCases, id: \.self) { action in
                        QuickActionChip(action: action) {
                            sendQuickAction(action)
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical)
        .background(Color(.systemGroupedBackground))
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(.separator)),
            alignment: .bottom
        )
    }
    
    private var welcomeMessage: some View {
        VStack(spacing: 16) {
            Image(systemName: "brain.head.profile")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            Text("Hi! I'm your AI Coach")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("I'm here to help you prepare for your test. Ask me anything!")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Try asking:")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.secondary)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("• \"Explain this question\"")
                    Text("• \"What does this road sign mean?\"")
                    Text("• \"Why did I fail the last test?\"")
                    Text("• \"Give me 5 hard questions\"")
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.secondarySystemGroupedBackground))
            .cornerRadius(12)
        }
        .padding()
    }
    
    private var inputArea: some View {
        VStack(spacing: 0) {
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(.separator))
            
            HStack(spacing: 12) {
                TextField("Ask your AI coach...", text: $messageText, axis: .vertical)
                    .focused($isTextFieldFocused)
                    .padding(12)
                    .background(Color(.systemGray6))
                    .cornerRadius(20)
                    .lineLimit(1...4)
                
                Button(action: sendMessage) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.title2)
                        .foregroundColor(messageText.isEmpty ? .gray : .blue)
                }
                .disabled(messageText.isEmpty)
            }
            .padding()
        }
        .background(Color(.systemBackground))
    }
    
    private func loadInitialMessages() {
        // Load any previous chat history if needed
        // For now, start with empty messages
    }
    
    private func sendMessage() {
        guard !messageText.isEmpty else { return }
        
        let userMessage = ChatMessage(
            content: messageText,
            isFromUser: true,
            timestamp: Date()
        )
        
        messages.append(userMessage)
        let messageToSend = messageText
        messageText = ""
        isTextFieldFocused = false
        
        // Simulate AI response
        simulateAIResponse(to: messageToSend)
    }
    
    private func sendQuickAction(_ action: QuickAction) {
        let userMessage = ChatMessage(
            content: action.message,
            isFromUser: true,
            timestamp: Date()
        )
        
        messages.append(userMessage)
        simulateAIResponse(to: action.message)
    }
    
    private func simulateAIResponse(to userMessage: String) {
        isTyping = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            isTyping = false
            
            let aiResponse = generateAIResponse(for: userMessage)
            let aiMessage = ChatMessage(
                content: aiResponse,
                isFromUser: false,
                timestamp: Date()
            )
            
            messages.append(aiMessage)
        }
    }
    
    private func generateAIResponse(for message: String) -> String {
        let lowerMessage = message.lowercased()
        
        if lowerMessage.contains("sign") {
            return "Great question about road signs! Traffic signs are crucial for safe driving. For example, a red octagonal sign means STOP - you must come to a complete stop. Would you like me to quiz you on different types of signs?"
        } else if lowerMessage.contains("test") || lowerMessage.contains("exam") {
            return "I can help you prepare for your test! Based on your progress, I recommend focusing on your weak areas: School Zones and Parking Rules. Would you like me to create a custom practice session for these topics?"
        } else if lowerMessage.contains("hard questions") || lowerMessage.contains("difficult") {
            return "Here are 3 challenging DMV questions:\n\n1. When parallel parking, how far from the curb should your car be?\n2. What's the speed limit in a school zone when children are present?\n3. Who has the right of way at a 4-way stop?\n\nWould you like to answer these, or shall I give you more questions?"
        } else if lowerMessage.contains("help") || lowerMessage.contains("explain") {
            return "I'm here to help! I can explain any driving concept, help you understand road signs, create practice questions, or analyze your performance. What specific topic would you like to focus on?"
        } else {
            return "Thanks for your question! Based on your current progress, I think focusing on understanding the fundamentals will really help. Is there a specific driving topic or rule you'd like me to explain in detail?"
        }
    }
}

// MARK: - Chat Message Model
struct ChatMessage: Identifiable, Codable {
    let id = UUID()
    let content: String
    let isFromUser: Bool
    let timestamp: Date
}

// MARK: - Quick Actions
enum QuickAction: String, CaseIterable {
    case explainQuestion = "Explain a question"
    case roadSigns = "Road sign meanings"
    case testAnalysis = "Analyze my test results"
    case hardQuestions = "Give me hard questions"
    case studyPlan = "Create study plan"
    
    var message: String {
        switch self {
        case .explainQuestion:
            return "Can you explain this question to me?"
        case .roadSigns:
            return "What does this road sign mean?"
        case .testAnalysis:
            return "Why did I fail my last test?"
        case .hardQuestions:
            return "Give me 5 hard questions"
        case .studyPlan:
            return "Create a study plan for me"
        }
    }
    
    var icon: String {
        switch self {
        case .explainQuestion: return "questionmark.circle"
        case .roadSigns: return "sign.marker"
        case .testAnalysis: return "chart.bar"
        case .hardQuestions: return "brain"
        case .studyPlan: return "calendar"
        }
    }
}

// MARK: - Supporting Views
struct ChatMessageRow: View {
    let message: ChatMessage
    
    var body: some View {
        HStack {
            if message.isFromUser {
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(message.content)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(16, corners: [.topLeft, .topRight, .bottomLeft])
                    
                    Text(message.timestamp, style: .time)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: UIScreen.main.bounds.width * 0.7, alignment: .trailing)
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "brain.head.profile")
                            .font(.caption)
                            .foregroundColor(.blue)
                            .frame(width: 20, height: 20)
                            .background(Color.blue.opacity(0.1))
                            .clipShape(Circle())
                        
                        Text(message.content)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(16, corners: [.topLeft, .topRight, .bottomRight])
                    }
                    
                    Text(message.timestamp, style: .time)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .padding(.leading, 28)
                }
                .frame(maxWidth: UIScreen.main.bounds.width * 0.8, alignment: .leading)
                
                Spacer()
            }
        }
    }
}

struct QuickActionChip: View {
    let action: QuickAction
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 6) {
                Image(systemName: action.icon)
                    .font(.caption)
                
                Text(action.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.systemGray6))
            .cornerRadius(16)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct TypingIndicator: View {
    @State private var animationPhase = 0
    
    var body: some View {
        HStack {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "brain.head.profile")
                    .font(.caption)
                    .foregroundColor(.blue)
                    .frame(width: 20, height: 20)
                    .background(Color.blue.opacity(0.1))
                    .clipShape(Circle())
                
                HStack(spacing: 4) {
                    ForEach(0..<3) { index in
                        Circle()
                            .fill(Color.gray)
                            .frame(width: 6, height: 6)
                            .scaleEffect(animationPhase == index ? 1.3 : 1.0)
                            .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true).delay(Double(index) * 0.2), value: animationPhase)
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(16, corners: [.topLeft, .topRight, .bottomRight])
            }
            
            Spacer()
        }
        .onAppear {
            animationPhase = 0
        }
    }
}

// MARK: - Helper Extensions
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

// MARK: - Preview
#Preview {
    AICoachView()
        .environmentObject({
            let manager = AppStateManager()
            manager.loadDemoData()
            return manager
        }())
} 