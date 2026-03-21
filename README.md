# Resume Job Match Analyzer

> An AI-powered Flutter Web application that analyzes how well your resume matches any job description — built with Claude AI (Anthropic).

---

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Running the App](#running-the-app)
- [CORS Fix (Proxy Server)](#cors-fix-proxy-server)
- [How to Use](#how-to-use)
- [API Integration](#api-integration)
- [Build for Production](#build-for-production)
- [Deployment](#deployment)
- [API Key Security](#api-key-security)
- [Dependencies](#dependencies)
- [Troubleshooting](#troubleshooting)
- [License](#license)

---

## Overview

**Resume Job Match Analyzer** is a Flutter Web app that takes your resume and a job description as input, sends them to the Claude AI API, and returns a structured analysis including:

- A **match score** from 0 to 100
- A list of **strengths** your resume already has
- A list of **missing skills** vs the job requirements
- **Actionable suggestions** to improve your application

The UI is inspired by the ChatGPT v4.5 dark design — clean, modern, and fully responsive on desktop and mobile.

---

## Features

- AI-powered match score (0–100) with animated circular indicator
- Strengths, Missing Skills, and Suggestions displayed as card lists
- ChatGPT-style dark sidebar with navigation and session history
- Loading animation with step-by-step progress indicators
- Copy results to clipboard in one click
- Error handling for API failures, network issues, and invalid input
- Word count indicator on both input fields
- Color-coded score labels (Excellent / Good / Fair / Low)
- Fully responsive layout (desktop + mobile)

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter 3.10+ (Web) |
| Language | Dart 3.0+ |
| AI API | Anthropic Claude (claude-3-5-sonnet-20241022) |
| HTTP Client | http package |
| Fonts | Google Fonts — Plus Jakarta Sans, Source Code Pro |
| Animations | flutter_animate |
| Progress UI | percent_indicator |
| Proxy Server | Node.js (for CORS on Flutter Web) |

---

## Project Structure

```
resume_job_match_analyzer/
│
├── pubspec.yaml                  ← Dependencies and Flutter config
├── proxy_server.js               ← Node.js CORS proxy (required for web)
├── README.md                     ← This file
│
└── lib/
    ├── main.dart                 ← App entry point + dark theme setup
    ├── home_screen.dart          ← Full UI: sidebar, inputs, results
    ├── ai_service.dart           ← Anthropic Claude API integration
    └── result_model.dart         ← Data model + safe JSON parsing
```

### File Responsibilities

**`main.dart`**
Bootstraps the Flutter app, configures the Material dark theme using Plus Jakarta Sans and the ChatGPT color palette.

**`home_screen.dart`**
Contains the entire UI — sidebar navigation, resume and job description input fields, the Analyze button, loading states, and the results section with score card and three detail cards.

**`ai_service.dart`**
Handles all communication with the Anthropic API. Builds the request payload, sends it through the proxy, parses the response, and throws typed exceptions on failure.

**`result_model.dart`**
Defines the `AnalysisResult` data class. Handles safe JSON parsing with null checks and type coercion. Provides helper getters like `scoreLabel` and `scorePercent`.

---

## Getting Started

### Prerequisites

Make sure you have the following installed:

```bash
# Check Flutter version (requires 3.10 or higher)
flutter --version

# Check Node.js (required for the CORS proxy)
node --version
```

Install Flutter: https://docs.flutter.dev/get-started/install  
Install Node.js: https://nodejs.org/

### 1. Clone or download the project

```bash
git clone https://github.com/yourusername/resume-job-match-analyzer.git
cd resume-job-match-analyzer
```

### 2. Install Flutter dependencies

```bash
flutter pub get
```

### 3. Add your Anthropic API key

Open `lib/ai_service.dart` and replace the placeholder:

```dart
static const String _apiKey = 'YOUR_ANTHROPIC_API_KEY';
```

With your actual key:

```dart
static const String _apiKey = 'sk-ant-api03-xxxxxxxxxxxxxxxx';
```

Get your API key from: https://console.anthropic.com/settings/keys

---

## Running the App

Flutter Web cannot directly call the Anthropic API due to browser CORS restrictions. You need to run the Node.js proxy server alongside the app.

### Step 1 — Start the proxy server (Terminal 1)

```bash
node proxy_server.js
```

You should see:

```
✅ Proxy running at http://localhost:3000
   Flutter Web → proxy → api.anthropic.com
```

Keep this terminal open while using the app.

### Step 2 — Run the Flutter app (Terminal 2)

**On Mac without Chrome:**
```bash
flutter run -d web-server --web-port 8080
```
Then open `http://localhost:8080` in Safari or any browser.

**On Mac/Windows with Chrome:**
```bash
flutter run -d chrome
```

**List all available devices first:**
```bash
flutter devices
```

---

## CORS Fix (Proxy Server)

### Why is a proxy needed?

Browsers enforce a security policy called **CORS (Cross-Origin Resource Sharing)** that blocks Flutter Web apps from making direct HTTP requests to external APIs like `api.anthropic.com`. The `proxy_server.js` runs locally and relays requests server-side — where CORS restrictions do not apply.

### Request flow

```
Flutter Web (browser)
       ↓  HTTP POST
Node.js Proxy (localhost:3000)
       ↓  HTTPS
api.anthropic.com
       ↑  JSON Response
Node.js Proxy
       ↑  JSON Response
Flutter Web (browser)
```

### Changing the proxy port

Edit `proxy_server.js`:
```js
const PORT = 3000; // change this if needed
```

And update `lib/ai_service.dart`:
```dart
static const String _baseUrl = 'http://localhost:3000';
```

---

## How to Use

### Step 1 — Open the app
Navigate to `http://localhost:8080` in your browser after starting both servers.

### Step 2 — Paste your resume
Copy your full resume text (work experience, skills, education) and paste it into the left input field labeled **"Your Resume"**.

### Step 3 — Paste the job description
Copy the complete job posting and paste it into the right field labeled **"Job Description"**. Include all requirements and responsibilities for the most accurate result.

### Step 4 — Click Analyze Match
Click the green **Analyze Match** button. The AI will process your inputs — this typically takes 5–15 seconds.

### Step 5 — Review your results

| Section | What it shows |
|---|---|
| Match Score | 0–100% circular indicator with a color-coded label |
| Strengths | What your resume already does well for this role |
| Missing Skills | Gaps between your profile and the job requirements |
| Suggestions | Specific actions to improve your resume for this role |

**Score guide:**

| Score | Label | Meaning |
|---|---|---|
| 80–100 | Excellent Match | Apply with confidence |
| 60–79 | Good Match | Minor gaps to address |
| 40–59 | Fair Match | Significant tailoring needed |
| 0–39 | Low Match | Major skill gaps exist |

### Step 6 — Improve and re-analyze
Update your resume based on the suggestions, paste the revised version, and run a new analysis to track your score improvement.

### Tips for best results
- Paste your **full resume**, not a short summary
- Include the **complete job posting** with all sections
- Run a **separate analysis per role**
- Aim for a score of **75 or higher** before applying

---

## API Integration

The app uses the Anthropic Messages API:

```
Endpoint  : https://api.anthropic.com/v1/messages
Model     : claude-3-5-sonnet-20241022
Max tokens: 1024
```

### System prompt sent to Claude

```
You are an expert technical recruiter with 15+ years of experience.
Analyze the resume and job description.
Return ONLY a valid JSON object with NO additional text:

{
  "match_score": <integer 0-100>,
  "strengths": [<string>, ...],
  "missing_skills": [<string>, ...],
  "suggestions": [<string>, ...]
}
```

### Response parsing

`result_model.dart` handles all JSON parsing safely:
- Null-safe field access with fallback values
- Type coercion for score (handles int, double, or string)
- List validation with empty array fallback
- Score clamped to the 0–100 range

---

## Build for Production

```bash
flutter build web --release
```

The output is placed in `build/web/`. This folder can be deployed to any static hosting service.

---

## Deployment

| Platform | Command / Steps |
|---|---|
| **Firebase Hosting** | `firebase init hosting` → set public dir to `build/web` → `firebase deploy` |
| **Vercel** | `vercel --prod` → set output directory to `build/web` |
| **Netlify** | Drag and drop the `build/web/` folder into the Netlify dashboard |
| **GitHub Pages** | Push contents of `build/web/` to the `gh-pages` branch |

> **Important:** For production, replace `proxy_server.js` with a real backend (e.g. a Cloud Function, a Vercel API route, or a Node.js server). Never expose your API key in the frontend build.

---

## API Key Security

### Development (local only)
Paste your key directly in `ai_service.dart`. This is acceptable for local use only — never commit it to a public repository.

### Production — use dart-define
```bash
flutter build web --release --dart-define=API_KEY=sk-ant-api03-xxx
```

Then read it in your code:
```dart
static const String _apiKey = String.fromEnvironment('API_KEY');
```

### Best practice
Route all AI requests through a server-side function or backend that holds the API key. The Flutter Web frontend should never have direct access to the raw key.

---

## Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.2.1              # HTTP requests to proxy and API
  google_fonts: ^6.2.1      # Plus Jakarta Sans + Source Code Pro
  flutter_animate: ^4.5.0   # Entrance animations and transitions
  percent_indicator: ^4.2.3  # Animated circular score indicator
```

---

## Troubleshooting

### Network error / CORS error
**Cause:** The proxy server is not running.  
**Fix:** Run `node proxy_server.js` in a separate terminal before launching the app.

### 400 Bad Request
**Cause:** Invalid model name or malformed request body.  
**Fix:** Make sure the model in `ai_service.dart` is set to `claude-3-5-sonnet-20241022`.

### 401 Unauthorized
**Cause:** Invalid or missing API key.  
**Fix:** Double-check your key at https://console.anthropic.com/settings/keys.

### 429 Too Many Requests
**Cause:** Rate limit exceeded.  
**Fix:** Wait 30–60 seconds and try again. Check usage at https://console.anthropic.com/usage.

### pubspec.yaml error — "Unexpected child web"
**Cause:** The `web:` block under `flutter:` is not a valid pubspec key.  
**Fix:** Remove the `web:` section. The `flutter:` section should only contain `uses-material-design: true`.

### App not loading in Safari
**Fix:** Visit `http://localhost:8080` (not https) and ensure the Flutter process is running with `-d web-server`.

### flutter pub get fails
**Fix:** Run `flutter upgrade` to update to the latest stable Flutter, then retry.

---

## License

This project is released under the MIT License. You are free to use, modify, and distribute it for personal or commercial purposes.

---

Built with Flutter and Claude AI by Anthropic.
