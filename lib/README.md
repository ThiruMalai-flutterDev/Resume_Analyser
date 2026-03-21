# 🎯 Resume Job Match Analyzer

A Flutter Web application powered by Claude AI that analyzes how well your resume matches a job description.

---

## ✨ Features
- **AI-Powered Match Score (0–100)** with visual circular indicator
- **Strengths** — What your resume does well
- **Missing Skills** — Gaps vs the job requirements
- **Suggestions** — Actionable advice to improve your application
- ChatGPT v4.5-inspired dark UI with sidebar, animations, and history
- Copy results to clipboard
- Responsive (desktop + mobile)

---

## 📁 File Structure

```
resume_job_match_analyzer/
├── pubspec.yaml
└── lib/
    ├── main.dart          ← App entry point + theme
    ├── home_screen.dart   ← Full UI (sidebar, inputs, results)
    ├── ai_service.dart    ← Anthropic Claude API integration
    └── result_model.dart  ← Data model + JSON parsing
```

---

## 🚀 Setup

### 1. Prerequisites
```bash
flutter --version   # Requires Flutter 3.10+
```

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Add your API key
Open `lib/ai_service.dart` and replace:
```dart
static const String _apiKey = 'YOUR_ANTHROPIC_API_KEY';
```
with your actual key from https://console.anthropic.com/

### 4. Run on web
```bash
flutter run -d chrome
```

---

## 🏗️ Build for Production
```bash
flutter build web --release
```
Output is in `build/web/` — deploy to any static host.

---

## ☁️ Deployment Options

| Platform | Steps |
|----------|-------|
| **Firebase Hosting** | `firebase init hosting` → `firebase deploy` |
| **Vercel** | `vercel --prod` (set output dir to `build/web`) |
| **Netlify** | Drag `build/web/` folder into Netlify dashboard |
| **GitHub Pages** | Push `build/web/` to `gh-pages` branch |

---

## 🔑 API Key Security (Production)
- **Never** hardcode your API key in production builds
- Use `--dart-define=API_KEY=sk-...` and read via `String.fromEnvironment('API_KEY')`
- Or use a backend proxy so the key never reaches the browser

---

## 🎨 UI Design
Inspired by the ChatGPT v4.5 dark interface:
- **Background**: `#212121`
- **Sidebar**: `#171717`  
- **Accent**: `#10A37F` (ChatGPT green)
- **Font**: Plus Jakarta Sans + Source Code Pro

---

## 📦 Dependencies
```yaml
http: ^1.2.1              # API calls
google_fonts: ^6.2.1      # Plus Jakarta Sans + Source Code Pro
flutter_animate: ^4.5.0   # Smooth entrance animations
percent_indicator: ^4.2.3  # Circular score indicator
```
