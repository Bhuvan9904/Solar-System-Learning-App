# Solar System Explorer

An immersive Flutter learning experience that helps students and enthusiasts travel through our solar system. Navigate richly illustrated planet profiles, compare celestial bodies side by side, and challenge yourself with adaptive quizzes packaged in a vibrant, animated UI.

## ✨ Features
- **Interactive journey:** Launch from a cinematic home screen into an orbit view of the solar system, complete with smooth animations and tappable planets.
- **Planet encyclopedia:** Browse curated planet cards with key facts, imagery, and callouts for standout characteristics.
- **Smart quiz engine:** Practice with multiple-choice, true/false, identification, and numeric comparison questions sourced from structured JSON, complete with instant feedback and celebration moments.
- **Comparison lab:** Contrast planet sizes, orbits, and atmospheres in a dedicated screen designed for visual learners.
- **Personalized progress:** Onboarding flow, saved preferences, and quiz progress tracking backed by `shared_preferences`.
- **Polished design system:** Material 3 theming, Riverpod-powered state management, and responsive layouts optimized for phone and tablet.

## 🚀 Quick Start

### Prerequisites
- [Flutter](https://docs.flutter.dev/get-started/install) 3.19 or newer
- Dart SDK (bundled with Flutter)
- Android Studio or Xcode for device simulators (optional but recommended)

### Installation
```bash
git clone https://github.com/Bhuvan9904/Solar-System-Learning-App.git
cd Solar-System-Learning-App
flutter pub get
flutter run
```

> Tip: If you prefer the original folder name (`solar_system`), clone into that path or move the contents after cloning—the project uses relative asset paths and will work either way.

## 🗂️ Project Tour
- `lib/screens` – Feature screens such as onboarding, planet details, quizzes, comparisons, and settings.
- `lib/services` – Local preference handling and data loaders.
- `assets/data` – JSON questions and planetary reference data.
- `assets/images` – High-resolution illustrations and quiz imagery.

## 🧰 Tech Stack
- Flutter & Dart
- Riverpod for state management
- Shared Preferences for lightweight persistence
- Custom animations, particle painters, and Material 3 components

## 🤝 Contributing
Contributions and learning resources are welcome! Feel free to fork the repo, open issues, or submit pull requests with enhancements and bug fixes.

## 📄 License
This project is distributed under the MIT License. See `LICENSE` for details.

---

Happy space exploring! 🌌
