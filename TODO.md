# TechPrep AI / Interview Prep App - Implementation Checklist

## Foundation
- [x] Replace `lib/main.dart` with app-wide initialization (Firebase, theme, routing)

- [ ] Add core folders: `lib/core`, `lib/common`, `lib/features`
- [ ] Add dependency injection via `provider`

## Firebase Integration
- [ ] Create `FirebaseService` initialization helpers
- [ ] Create `AuthService` (email/password, Google sign-in, forgot password, logout)
- [ ] Create Firestore repositories for:
  - [ ] users profile
  - [ ] quiz attempts/results
  - [ ] interview attempts

## Models
- [ ] Create models (UserProfile, QuizQuestion, QuizAttempt, InterviewAttempt, etc.)

## UI / Navigation Skeleton
- [ ] Splash Screen
- [ ] Onboarding
- [ ] Login
- [ ] Registration
- [ ] Forgot Password
- [ ] Home Dashboard
- [ ] Quiz Categories
- [ ] Quiz Screen (timer + MCQ UI)
- [ ] Result Screen
- [ ] AI Interview Screen (levels + voice/text stubs)
- [ ] Profile Screen
- [ ] Leaderboard
- [ ] Settings
- [ ] Admin Panel

## Quiz Engine (functional core)
- [ ] Countdown timer + negative marking
- [ ] Random question selection
- [ ] Instant result + explanations
- [ ] Bookmark questions
- [ ] Retry + review incorrect

## AI Interview Engine
- [ ] Gemini/OpenAI API client (prompting + parsing)
- [ ] Interview flow (beginner/intermediate/advanced)
- [ ] Generate improvement tips

## Analytics / Gamification
- [ ] FL Chart accuracy trend + subject-wise performance
- [ ] XP, badges, streaks
- [ ] Leaderboard integration

## Offline + Caching
- [ ] Cache quiz content locally (using SharedPreferences)

## Security / Anti-cheat (basic client enforcement + rules plan)
- [ ] Firestore security rules plan
- [ ] Client timer enforcement

## Admin Features
- [ ] Add/edit/delete quiz UI
- [ ] Push notifications stub via FCM
- [ ] Basic analytics screen

