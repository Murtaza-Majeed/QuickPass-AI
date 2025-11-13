# QuickPass AI - iOS App

QuickPass AI is an intelligent certification prep app built with SwiftUI. It provides AI-powered tutoring for various certification exams, starting with DMV driver's license tests.

## About

QuickPass AI is designed to help users prepare for certification exams through personalized AI-powered learning experiences. The app offers interactive study sessions, practice quizzes, and an intelligent coaching system that adapts to each user's learning progress.

**Developers:** Murtaza Majeed & Juan Pablo

## Features

### 🏠 Home Dashboard
- Personalized greeting with progress summary
- Current track status and readiness percentage
- Quick action buttons for instant learning
- Recent activity overview

### 🎯 Track Selector
- Multiple certification tracks (DMV, Citizenship, Food Handler, etc.)
- Visual progress indicators for each track
- Easy switching between different certifications

### 📚 Learning Hub
- **Learn**: AI-led sessions, flashcards, video tutorials
- **Practice**: Smart quizzes, topic-specific practice
- **Mock Test**: Full-length practice exams
- **Boost Mode**: Intensive last-minute preparation

### 🤖 AI Coach
- Chat-style interface for personalized help
- Quick action buttons for common questions
- Context-aware responses based on user progress
- Explains concepts and provides study guidance

### 👤 Profile & Progress
- User stats and achievements
- Badge system for motivation
- Recent activity tracking
- Settings and preferences

## Architecture

The app follows MVVM (Model-View-ViewModel) architecture with SwiftUI:

### Core Structure
```
QuickPassAI/
├── QuickPassAIApp.swift           # App entry point
├── ContentView.swift              # Main navigation controller
├── Core/
│   ├── Models/
│   │   ├── Track.swift           # Track and progress models
│   │   └── User.swift            # User and preferences models
│   └── Managers/
│       └── AppStateManager.swift # Central state management
└── Features/
    ├── Home/
    │   └── HomeView.swift        # Dashboard
    ├── TrackSelector/
    │   └── TrackSelectorView.swift # Track selection
    ├── Learning/
    │   └── LearningHubView.swift # Learning interface
    ├── AICoach/
    │   └── AICoachView.swift     # AI chat interface
    ├── Practice/
    │   └── PracticeView.swift    # Practice modes
    └── Profile/
        └── ProfileView.swift     # User profile
```

### Key Components

#### Models
- **TrackType**: Enum for different certification types
- **TrackProgress**: Individual track progress and stats
- **User**: User profile and overall progress
- **QuizResult**: Quiz performance data
- **Badge**: Achievement system

#### State Management
- **AppStateManager**: Central `ObservableObject` managing app state
- Persistent data storage using UserDefaults
- Environment object pattern for state sharing

#### UI Components
- Modular view components following SwiftUI best practices
- Consistent design system with reusable components
- Adaptive layouts supporting all screen sizes

## Getting Started

### Prerequisites
- Xcode 15.0 or later
- iOS 17.0 or later
- Swift 5.9 or later

### Installation
1. Clone the repository
2. Open `QuickPassAI.xcodeproj` in Xcode
3. Build and run the project

### Demo Data
The app includes demo data for testing:
- Demo user "Sohrab" with 65% DMV progress
- Sample quiz history and badges
- Mock progress across different areas

## Current Status

### ✅ Implemented
- Complete app navigation structure
- User onboarding flow
- Home dashboard with progress tracking
- Track selector with visual progress
- Learning hub with tabbed interface
- AI Coach chat interface
- Profile view with stats and settings
- Practice view with different modes
- Data persistence and state management

### 🚧 In Development
- Actual quiz implementation
- Real AI integration
- Content management system
- Video tutorial integration
- Voice mode functionality

### 📋 Planned Features
- Push notifications
- Offline mode
- Social features and leaderboards
- Advanced analytics
- Multiple language support

## Technical Details

### SwiftUI Features Used
- `@StateObject` and `@EnvironmentObject` for state management
- `NavigationView` and `TabView` for navigation
- Custom modifiers and view builders
- `@FocusState` for keyboard management
- Sheet presentations for modals

### Design Patterns
- MVVM architecture
- Protocol-oriented programming
- Dependency injection through environment objects
- Reactive programming with Combine publishers

### Performance Optimizations
- Lazy loading with `LazyVStack` and `LazyVGrid`
- Efficient data structures
- Minimal view updates through proper state management
- Memory-efficient image handling

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- Built with SwiftUI and Swift
- Icons from SF Symbols
- Follows Apple Human Interface Guidelines
- Inspired by modern learning apps and AI-powered education tools 