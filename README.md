# CalorieTracker — Family Nutrition App for iPhone

A full-featured iOS calorie & nutrition tracker with **speech recognition** for hands-free food logging, built with SwiftUI and SwiftData.

## Features

- **Food Diary** — Log meals across Breakfast, Lunch, Dinner, and Snacks
- **Calorie & Macro Tracking** — Protein, carbs, fat, fiber with animated ring UI
- **Voice Logging** — Say "I had 200g of chicken and a banana for lunch" and the app logs it automatically
- **Food Search** — USDA FoodData Central database (250,000+ foods) + built-in common foods
- **Barcode Scanner** — Scan packaged food barcodes via Open Food Facts
- **Water Tracking** — Daily water intake with quick-add buttons
- **Weight Tracking** — Log weight with trend chart
- **Progress Charts** — 7/30-day calorie and weight trends using Swift Charts
- **Family Profiles** — Switch between multiple user profiles
- **BMR/TDEE Calculator** — Auto-calculates daily calorie goal based on age, weight, height, activity

## Requirements

- Xcode 15+
- iOS 17+
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) for project generation

## Setup

### 1. Install XcodeGen

```bash
brew install xcodegen
```

### 2. Get a free USDA API key (optional but recommended)

Register at https://fdc.nal.usda.gov/api-guide.html for a free key.  
Without a key the app falls back to `DEMO_KEY` (30 req/min, 50 req/day).

Open `CalorieTracker/Utilities/Constants.swift` and set:
```swift
static let usdaApiKey = "YOUR_KEY_HERE"
```

### 3. Generate Xcode project

```bash
cd /path/to/CalorieTracker-repo
xcodegen generate
open CalorieTracker.xcodeproj
```

### 4. Build & Run

Select your iPhone or simulator target in Xcode and hit **Run** (⌘R).

On first launch the app asks for:
- **Microphone** — required for voice food logging
- **Speech Recognition** — required for voice food logging  
- **Camera** — required for barcode scanning

## Architecture

```
CalorieTracker/
├── App/                    # Entry point, tab bar
├── Models/                 # SwiftData @Model classes
├── Views/
│   ├── Dashboard/          # Today summary, calorie ring
│   ├── FoodDiary/          # Meal log, food search, add food
│   ├── Speech/             # Voice input + NLP confirmation
│   ├── Water/              # Water tracker
│   ├── Progress/           # Charts & history
│   └── Profile/            # User & family management
├── Services/               # USDA API, speech recognition, NLP parser
├── Utilities/              # Built-in food DB, calculators, extensions
└── Resources/              # Info.plist, assets
```

**Stack:** SwiftUI · SwiftData · SFSpeechRecognizer · AVFoundation · Swift Charts · NaturalLanguage framework
